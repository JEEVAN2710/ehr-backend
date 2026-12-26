package main

import (
	"crypto/sha256"
	"encoding/json"
	"fmt"
	"os"
	"strconv"
	"time"

	"github.com/hyperledger/fabric-chaincode-go/shim"
	"github.com/hyperledger/fabric-contract-api-go/contractapi"
)

// MedicalAuditContract provides functions for managing medical audit trail
type MedicalAuditContract struct {
	contractapi.Contract
}

// AuditEntry represents a single audit log entry
type AuditEntry struct {
	RecordID  string `json:"recordId"`
	Action    string `json:"action"`
	UserID    string `json:"userId"`
	DataHash  string `json:"dataHash"`
	Timestamp string `json:"timestamp"`
	Metadata  string `json:"metadata"`
	TxID      string `json:"txId"`
}

// AuditCountKey is the key used to track total audit count
const AuditCountKey = "AUDIT_COUNT"

// InitLedger initializes the chaincode
func (s *MedicalAuditContract) InitLedger(ctx contractapi.TransactionContextInterface) error {
	// Initialize audit count to 0
	err := ctx.GetStub().PutState(AuditCountKey, []byte("0"))
	if err != nil {
		return fmt.Errorf("failed to initialize audit count: %v", err)
	}
	return nil
}

// LogAudit creates a new audit entry for a medical record
func (s *MedicalAuditContract) LogAudit(ctx contractapi.TransactionContextInterface, recordId string, action string, userId string, dataHash string, metadata string) (string, error) {

	// Get current timestamp
	txTimestamp, err := ctx.GetStub().GetTxTimestamp()
	if err != nil {
		return "", fmt.Errorf("failed to get timestamp: %v", err)
	}
	timestamp := time.Unix(txTimestamp.GetSeconds(), 0).UTC().Format(time.RFC3339)

	// Get transaction ID
	txID := ctx.GetStub().GetTxID()

	// Create audit entry
	entry := AuditEntry{
		RecordID:  recordId,
		Action:    action,
		UserID:    userId,
		DataHash:  dataHash,
		Timestamp: timestamp,
		Metadata:  metadata,
		TxID:      txID,
	}

	// Create composite key: audit~recordId~txID
	compositeKey, err := ctx.GetStub().CreateCompositeKey("audit", []string{recordId, txID})
	if err != nil {
		return "", fmt.Errorf("failed to create composite key: %v", err)
	}

	// Marshal and store
	entryJSON, err := json.Marshal(entry)
	if err != nil {
		return "", fmt.Errorf("failed to marshal audit entry: %v", err)
	}

	err = ctx.GetStub().PutState(compositeKey, entryJSON)
	if err != nil {
		return "", fmt.Errorf("failed to put audit entry: %v", err)
	}

	// Store/update the record hash
	hashKey := "hash~" + recordId
	err = ctx.GetStub().PutState(hashKey, []byte(dataHash))
	if err != nil {
		return "", fmt.Errorf("failed to store record hash: %v", err)
	}

	// Increment audit count
	countBytes, _ := ctx.GetStub().GetState(AuditCountKey)
	count := 0
	if countBytes != nil {
		count, _ = strconv.Atoi(string(countBytes))
	}
	count++
	err = ctx.GetStub().PutState(AuditCountKey, []byte(strconv.Itoa(count)))
	if err != nil {
		return "", fmt.Errorf("failed to update audit count: %v", err)
	}

	return txID, nil
}

// GetRecordAudits returns all audit entries for a specific record
func (s *MedicalAuditContract) GetRecordAudits(ctx contractapi.TransactionContextInterface, recordId string) ([]*AuditEntry, error) {

	// Query using composite key prefix
	resultsIterator, err := ctx.GetStub().GetStateByPartialCompositeKey("audit", []string{recordId})
	if err != nil {
		return nil, fmt.Errorf("failed to get audits: %v", err)
	}
	defer resultsIterator.Close()

	var audits []*AuditEntry
	for resultsIterator.HasNext() {
		queryResponse, err := resultsIterator.Next()
		if err != nil {
			return nil, fmt.Errorf("failed to iterate: %v", err)
		}

		var entry AuditEntry
		err = json.Unmarshal(queryResponse.Value, &entry)
		if err != nil {
			return nil, fmt.Errorf("failed to unmarshal: %v", err)
		}
		audits = append(audits, &entry)
	}

	if audits == nil {
		audits = []*AuditEntry{}
	}

	return audits, nil
}

// VerifyIntegrity checks if the current data hash matches what is stored on the blockchain
func (s *MedicalAuditContract) VerifyIntegrity(ctx contractapi.TransactionContextInterface, recordId string, currentHash string) (string, error) {

	hashKey := "hash~" + recordId
	storedHashBytes, err := ctx.GetStub().GetState(hashKey)
	if err != nil {
		return "", fmt.Errorf("failed to get stored hash: %v", err)
	}

	storedHash := ""
	if storedHashBytes != nil {
		storedHash = string(storedHashBytes)
	}

	isValid := storedHash == currentHash

	result := map[string]interface{}{
		"isValid":    isValid,
		"storedHash": storedHash,
		"currentHash": currentHash,
		"matches":    isValid,
	}

	resultJSON, err := json.Marshal(result)
	if err != nil {
		return "", fmt.Errorf("failed to marshal result: %v", err)
	}

	return string(resultJSON), nil
}

// GetAuditCount returns the total number of audit entries
func (s *MedicalAuditContract) GetAuditCount(ctx contractapi.TransactionContextInterface) (int, error) {

	countBytes, err := ctx.GetStub().GetState(AuditCountKey)
	if err != nil {
		return 0, fmt.Errorf("failed to get audit count: %v", err)
	}

	if countBytes == nil {
		return 0, nil
	}

	count, err := strconv.Atoi(string(countBytes))
	if err != nil {
		return 0, fmt.Errorf("failed to parse audit count: %v", err)
	}

	return count, nil
}

// GenerateHash computes SHA-256 hash of the given data string
func (s *MedicalAuditContract) GenerateHash(ctx contractapi.TransactionContextInterface, data string) (string, error) {
	hash := sha256.Sum256([]byte(data))
	return fmt.Sprintf("0x%x", hash), nil
}

func main() {
	chaincode, err := contractapi.NewChaincode(&MedicalAuditContract{})
	if err != nil {
		fmt.Printf("Error creating medical-audit chaincode: %v\n", err)
		return
	}

	// CCaaS mode: run as a chaincode server
	ccAddr := os.Getenv("CHAINCODE_SERVER_ADDRESS")
	if ccAddr != "" {
		ccID := os.Getenv("CHAINCODE_ID")
		server := &shim.ChaincodeServer{
			CCID:    ccID,
			Address: ccAddr,
			CC:      chaincode,
			TLSProps: shim.TLSProperties{
				Disabled: true,
			},
		}
		fmt.Printf("Starting chaincode server at %s with ID %s\n", ccAddr, ccID)
		if err := server.Start(); err != nil {
			fmt.Printf("Error starting chaincode server: %v\n", err)
		}
	} else {
		// Traditional mode
		if err := chaincode.Start(); err != nil {
			fmt.Printf("Error starting medical-audit chaincode: %v\n", err)
		}
	}
}
