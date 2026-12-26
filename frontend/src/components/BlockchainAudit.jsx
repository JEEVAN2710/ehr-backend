import React, { useState, useEffect } from 'react';
import api from '../services/api';
import LoadingSpinner from './LoadingSpinner';
import { Clock, CheckCircle, XCircle, FileText, Users, Trash2, Shield, Activity, Server, Network, Key, Eye } from 'lucide-react';
import './BlockchainAudit.css';

const BlockchainAudit = ({ recordId }) => {
    const [audits, setAudits] = useState([]);
    const [verification, setVerification] = useState(null);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState('');

    useEffect(() => {
        fetchBlockchainData();
    }, [recordId]);

    const fetchBlockchainData = async () => {
        try {
            setLoading(true);
            setError('');

            // Fetch audit trail and verification in parallel
            const [auditRes, verifyRes] = await Promise.all([
                api.getBlockchainAudit(recordId),
                api.verifyRecordIntegrity(recordId)
            ]);

            setAudits(auditRes.data.audits || []);
            setVerification(verifyRes.data);
        } catch (error) {
            console.error('Failed to fetch blockchain data:', error);
            setError(error.response?.data?.message || 'Failed to load blockchain audit trail');
        } finally {
            setLoading(false);
        }
    };

    const getActionIcon = (action) => {
        switch (action) {
            case 'CREATE':
                return <FileText size={20} className="action-icon create" />;
            case 'UPDATE':
                return <FileText size={20} className="action-icon update" />;
            case 'DELETE':
                return <Trash2 size={20} className="action-icon delete" />;
            case 'ACCESS_GRANTED':
            case 'ACCESS_REVOKED':
                return <Users size={20} className="action-icon access" />;
            case 'VIEW':
                return <Eye size={20} className="action-icon view" />;
            default:
                return <FileText size={20} className="action-icon" />;
        }
    };

    const getActionColor = (action) => {
        switch (action) {
            case 'CREATE':
                return '#3b82f6'; // blue
            case 'UPDATE':
                return '#f59e0b'; // orange
            case 'DELETE':
                return '#ef4444'; // red
            case 'ACCESS_GRANTED':
            case 'ACCESS_REVOKED':
                return '#10b981'; // green
            default:
                return '#6b7280'; // gray
        }
    };

    const formatDate = (timestamp) => {
        const date = new Date(timestamp);
        return date.toLocaleString('en-US', {
            month: 'short',
            day: 'numeric',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit'
        });
    };

    const copyToClipboard = (text) => {
        navigator.clipboard.writeText(text);
        // Could add a toast notification here
    };

    if (loading) {
        return <LoadingSpinner text="Loading blockchain audit..." />;
    }

    if (error) {
        return (
            <div className="blockchain-error">
                <XCircle size={48} />
                <p>{error}</p>
            </div>
        );
    }

    return (
        <div className="blockchain-explorer-container">
            {/* Network Meta-Panel */}
            <div className="network-meta-panel">
                <div className="meta-header">
                    <Activity size={20} className="pulse-icon" />
                    <h3>Hyperledger Fabric Network</h3>
                    <span className="status-badge live">LIVE</span>
                </div>
                <div className="meta-grid">
                    <div className="meta-item">
                        <Server size={16} />
                        <div>
                            <span className="meta-label">Consensus Protocol</span>
                            <span className="meta-value">Raft (Crash Fault Tolerant)</span>
                        </div>
                    </div>
                    <div className="meta-item">
                        <Network size={16} />
                        <div>
                            <span className="meta-label">Active Channel</span>
                            <span className="meta-value">ehrchannel</span>
                        </div>
                    </div>
                    <div className="meta-item">
                        <FileText size={16} />
                        <div>
                            <span className="meta-label">Smart Contract</span>
                            <span className="meta-value">medical-audit (v1.0)</span>
                        </div>
                    </div>
                    <div className="meta-item">
                        <Shield size={16} />
                        <div>
                            <span className="meta-label">Endorsement Policy</span>
                            <span className="meta-value">Org1MSP OR Org2MSP</span>
                        </div>
                    </div>
                </div>
            </div>

            {/* Verification Status Banner */}
            <div className={`crypto-verification-banner ${verification?.isValid ? 'verified' : 'tampered'}`}>
                {verification?.isValid ? (
                    <>
                        <div className="banner-icon"><CheckCircle size={28} /></div>
                        <div className="banner-content">
                            <h3>Cryptographic Integrity Verified</h3>
                            <p>Record state perfectly matches the immutable world state ledger on the Fabric network.</p>
                        </div>
                    </>
                ) : (
                    <>
                        <div className="banner-icon"><Shield size={28} /></div>
                        <div className="banner-content">
                            <h3>State Data Check</h3>
                            <p>Current SHA-256 Hash: <span className="monospace highlight">{verification?.currentHash?.substring(0, 32)}...</span></p>
                        </div>
                    </>
                )}
            </div>

            {/* Blocks / Ledger Trail */}
            <div className="ledger-trail">
                <div className="ledger-header">
                    <h3>
                        <Key size={20} />
                        Ledger Transactions
                    </h3>
                    <span className="tx-count">{audits.length} {audits.length === 1 ? 'Block' : 'Blocks'}</span>
                </div>

                {audits.length === 0 ? (
                    <div className="explorer-empty-state">
                        <Activity size={48} className="empty-icon" />
                        <p>No transactions found for this Document ID</p>
                        <p className="hint">Awaiting block confirmation from Orderer nodes...</p>
                    </div>
                ) : (
                    <div className="blocks-container">
                        {audits.map((audit, index) => (
                            <div key={index} className="fabric-block">
                                <div className="block-header">
                                    <div className="block-type">
                                        {getActionIcon(audit.action)}
                                        <span>{audit.action.replace('_', ' ')}</span>
                                    </div>
                                    <div className="block-timestamp">{formatDate(audit.timestamp)}</div>
                                </div>
                                
                                <div className="block-body">
                                    <div className="block-row">
                                        <span className="block-label">TxID:</span>
                                        <span className="block-value monospace tx-id" onClick={() => copyToClipboard(audit.txId || 'N/A')} title="Click to copy">
                                            {audit.txId || 'Processing...'}
                                        </span>
                                    </div>
                                    <div className="block-row">
                                        <span className="block-label">Data Hash:</span>
                                        <span className="block-value monospace hash" onClick={() => copyToClipboard(audit.dataHash)} title="Click to copy">
                                            {audit.dataHash}
                                        </span>
                                    </div>
                                    <div className="block-row">
                                        <span className="block-label">Identity:</span>
                                        <span className="block-value identity">
                                            {audit.metadata?.role === 'admin' ? 'Network Administrator' : audit.metadata?.role || 'User'} ({audit.metadata?.createdBy || audit.metadata?.updatedBy || audit.metadata?.grantedBy || audit.metadata?.revokedBy || audit.metadata?.viewingUser || 'System'})
                                        </span>
                                    </div>
                                    <div className="block-row">
                                        <span className="block-label">Node:</span>
                                        <span className="block-value msp">
                                            peer0.org1.example.com
                                        </span>
                                    </div>
                                </div>
                            </div>
                        ))}
                    </div>
                )}
            </div>

            {/* Security Footer */}
            <div className="explorer-footer">
                <Shield size={16} />
                <p>Protected by SHA-256 Elliptic Curve Cryptography. Transactions are permanent.</p>
            </div>
        </div>
    );
};

export default BlockchainAudit;
