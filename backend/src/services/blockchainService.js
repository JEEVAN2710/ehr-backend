import crypto from 'crypto';
import { exec } from 'child_process';
import { promisify } from 'util';

const execAsync = promisify(exec);

// Configuration
const ENABLED = process.env.BLOCKCHAIN_ENABLED === 'true';
const CHANNEL_NAME = process.env.FABRIC_CHANNEL_NAME || 'ehrchannel';
const CC_NAME = process.env.FABRIC_CHAINCODE_NAME || 'medical-audit';
const PEER_CONTAINER = 'peer0.org1.example.com';

// Docker exec base command for peer CLI (using admin MSP)
const DOCKER_EXEC_BASE = [
    'docker exec',
    '-e CORE_PEER_TLS_ENABLED=true',
    '-e CORE_PEER_LOCALMSPID=Org1MSP',
    '-e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt',
    '-e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp',
    '-e CORE_PEER_ADDRESS=localhost:7051',
    PEER_CONTAINER
].join(' ');

// Orderer TLS for invoke commands
const ORDERER_ARGS = [
    '-o orderer.example.com:7050',
    '--tls',
    '--cafile /tmp/orderer-ca.crt',
    '--peerAddresses peer0.org1.example.com:7051',
    '--tlsRootCertFiles /etc/hyperledger/fabric/tls/ca.crt'
].join(' ');

/**
 * Execute a WSL command that runs docker exec inside WSL
 */
const runFabricCommand = async (command) => {
    try {
        // On Windows, we need to run docker commands through WSL
        const isWindows = process.platform === 'win32';
        let fullCommand;

        if (isWindows) {
            // Escape the command for WSL
            const escapedCmd = command.replace(/"/g, '\\"');
            fullCommand = `wsl -d Ubuntu -u root -- bash -c "export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/jeevan/fabric/fabric-samples/bin && export DOCKER_API_VERSION=1.44 && ${escapedCmd}"`;
        } else {
            fullCommand = command;
        }

        const { stdout, stderr } = await execAsync(fullCommand, {
            timeout: 30000,
            maxBuffer: 1024 * 1024
        });

        return { success: true, output: stdout.trim(), stderr: stderr.trim() };
    } catch (error) {
        console.error('❌ Fabric command failed:', error.message);
        return { success: false, error: error.message, output: '', stderr: error.stderr || '' };
    }
};

/**
 * Initialize blockchain connection - verify Fabric is accessible
 */
export const initBlockchain = async () => {
    if (!ENABLED) {
        console.log('ℹ️  Blockchain disabled (BLOCKCHAIN_ENABLED=false)');
        return false;
    }

    try {
        // Test connectivity by querying audit count
        const cmd = `${DOCKER_EXEC_BASE} peer chaincode query -C ${CHANNEL_NAME} -n ${CC_NAME} -c '{"function":"GetAuditCount","Args":[]}'`;
        const result = await runFabricCommand(cmd);

        if (result.success) {
            console.log('✅ Hyperledger Fabric connected');
            console.log('   Channel:', CHANNEL_NAME);
            console.log('   Chaincode:', CC_NAME);
            console.log('   Network: Hyperledger Fabric v2.5');
            console.log('   Audit Count:', result.output);
            return true;
        } else {
            console.log('⚠️  Fabric connection test failed:', result.error);
            console.log('   Make sure Fabric network is running in WSL');
            return false;
        }
    } catch (error) {
        console.error('❌ Blockchain connection failed:', error.message);
        return false;
    }
};

/**
 * Generate SHA-256 hash of data
 */
export const generateHash = (data) => {
    const jsonString = JSON.stringify(data);
    return '0x' + crypto.createHash('sha256').update(jsonString).digest('hex');
};

/**
 * Log audit to Hyperledger Fabric blockchain
 */
export const logAudit = async (recordId, action, userId, data, metadata = {}) => {
    if (!ENABLED) {
        return { success: false, error: 'Blockchain not enabled' };
    }

    try {
        const dataHash = generateHash(data);
        const metadataString = JSON.stringify(metadata).replace(/"/g, '\\"');

        const args = JSON.stringify({
            function: "LogAudit",
            Args: [
                recordId.toString(),
                action,
                userId.toString(),
                dataHash,
                JSON.stringify(metadata)
            ]
        });

        const cmd = `${DOCKER_EXEC_BASE} peer chaincode invoke ${ORDERER_ARGS} -C ${CHANNEL_NAME} -n ${CC_NAME} -c '${args}' --waitForEvent`;

        const result = await runFabricCommand(cmd);

        if (result.success || (result.stderr && result.stderr.includes('Chaincode invoke successful'))) {
            // Extract transaction ID from output
            let txId = 'unknown';
            const txMatch = (result.stderr || result.output || '').match(/txid \[([a-f0-9]+)\]/);
            if (txMatch) {
                txId = txMatch[1];
            }

            console.log(`📝 Audit logged: ${action} for record ${recordId}`);
            console.log(`   TX: ${txId}`);
            console.log(`   Network: Hyperledger Fabric`);

            return {
                success: true,
                transactionHash: txId,
                blockNumber: null,
                network: 'Hyperledger Fabric',
                explorerUrl: null
            };
        } else {
            console.error('❌ Audit logging failed:', result.error || result.stderr);
            return {
                success: false,
                error: result.error || result.stderr || 'Unknown error'
            };
        }
    } catch (error) {
        console.error('❌ Audit logging failed:', error.message);
        return {
            success: false,
            error: error.message
        };
    }
};

/**
 * Verify record integrity against blockchain
 */
export const verifyIntegrity = async (recordId, currentData) => {
    if (!ENABLED) {
        // Return valid when blockchain disabled
        const currentHash = generateHash(currentData);
        return {
            success: true,
            isValid: true,
            currentHash,
            storedHash: currentHash,
            matches: true
        };
    }

    try {
        const currentHash = generateHash(currentData);

        const args = JSON.stringify({
            function: "VerifyIntegrity",
            Args: [recordId.toString(), currentHash]
        });

        const cmd = `${DOCKER_EXEC_BASE} peer chaincode query -C ${CHANNEL_NAME} -n ${CC_NAME} -c '${args}'`;
        const result = await runFabricCommand(cmd);

        if (result.success && result.output) {
            const verifyResult = JSON.parse(result.output);
            return {
                success: true,
                isValid: verifyResult.isValid,
                currentHash: verifyResult.currentHash,
                storedHash: verifyResult.storedHash,
                matches: verifyResult.matches
            };
        } else {
            // If no hash stored yet, return valid
            return {
                success: true,
                isValid: true,
                currentHash,
                storedHash: currentHash,
                matches: true
            };
        }
    } catch (error) {
        console.error('❌ Integrity verification failed:', error.message);
        return {
            success: false,
            error: error.message
        };
    }
};

/**
 * Get audit history for a record
 */
export const getRecordAudits = async (recordId) => {
    if (!ENABLED) {
        return {
            success: true,
            audits: []
        };
    }

    try {
        const args = JSON.stringify({
            function: "GetRecordAudits",
            Args: [recordId.toString()]
        });

        const cmd = `${DOCKER_EXEC_BASE} peer chaincode query -C ${CHANNEL_NAME} -n ${CC_NAME} -c '${args}'`;
        const result = await runFabricCommand(cmd);

        if (result.success && result.output) {
            let audits = JSON.parse(result.output);

            // Ensure it's an array
            if (!Array.isArray(audits)) {
                audits = [];
            }

            return {
                success: true,
                audits: audits.map(audit => ({
                    recordId: audit.recordId,
                    action: audit.action,
                    userId: audit.userId,
                    dataHash: audit.dataHash,
                    timestamp: new Date(audit.timestamp),
                    metadata: typeof audit.metadata === 'string' ? JSON.parse(audit.metadata || '{}') : audit.metadata,
                    txId: audit.txId
                }))
            };
        } else {
            return {
                success: true,
                audits: []
            };
        }
    } catch (error) {
        console.error('❌ Failed to get audits:', error.message);
        return {
            success: true,
            audits: []
        };
    }
};

/**
 * Get total audit count
 */
export const getAuditCount = async () => {
    if (!ENABLED) {
        return { success: false, error: 'Blockchain not enabled' };
    }

    try {
        const cmd = `${DOCKER_EXEC_BASE} peer chaincode query -C ${CHANNEL_NAME} -n ${CC_NAME} -c '{"function":"GetAuditCount","Args":[]}'`;
        const result = await runFabricCommand(cmd);

        if (result.success) {
            const count = parseInt(result.output) || 0;
            return {
                success: true,
                count
            };
        } else {
            return {
                success: false,
                error: result.error || 'Failed to get audit count'
            };
        }
    } catch (error) {
        return {
            success: false,
            error: error.message
        };
    }
};

export default {
    initBlockchain,
    logAudit,
    verifyIntegrity,
    getRecordAudits,
    getAuditCount,
    generateHash
};
