import React, { useState, useEffect } from 'react';
import { docsAPI } from '../services/api';

export default function FileUpload() {
    const [documents, setDocuments] = useState([]);
    const [uploading, setUploading] = useState(false);
    const [message, setMessage] = useState('');

    useEffect(() => { loadDocs(); }, []);

    const loadDocs = async () => {
        try {
            const res = await docsAPI.list();
            setDocuments(res.data.documents);
        } catch (err) { console.error(err); }
    };

    const handleUpload = async (e) => {
        const file = e.target.files[0];
        if (!file) return;
        setUploading(true);
        setMessage('');
        try {
            const res = await docsAPI.upload(file);
            setMessage('Uploaded: ' + res.data.filename + ' (' + res.data.chunks_created + ' chunks created)');
            loadDocs();
        } catch (err) {
            setMessage('Error: ' + (err.response?.data?.detail || 'Upload failed'));
        }
        setUploading(false);
    };

    const handleDelete = async (id) => {
        if (!window.confirm('Delete this document?')) return;
        try {
            await docsAPI.remove(id);
            setMessage('Document deleted');
            loadDocs();
        } catch (err) { setMessage('Delete failed'); }
    };

    const formatSize = (bytes) => {
        if (bytes < 1024) return bytes + ' B';
        if (bytes < 1048576) return (bytes / 1024).toFixed(1) + ' KB';
        return (bytes / 1048576).toFixed(1) + ' MB';
    };

    return (
        <div className="upload-page">
            <div className="upload-card glow-card">
                <div className="page-header">
                    <div>
                        <h2 className="section-title">Document Management</h2>
                        <p className="section-subtitle">Upload files and keep your knowledge base current for RAG queries.</p>
                    </div>
                    <div className="status-pill">Supported formats: PDF, DOCX, TXT, CSV, XLSX</div>
                </div>
                <div className="upload-dropzone">
                    <p>Choose a file to upload and process automatically.</p>
                    <input type="file" onChange={handleUpload} disabled={uploading}
                        accept=".pdf,.docx,.txt,.csv,.xlsx" />
                    {uploading && <p className="upload-status">Processing document...</p>}
                </div>
                {message && <div className={`alert ${message.startsWith('Error') ? '' : 'alert--success'}`}>{message}</div>}
                <h3 style={{ marginBottom: 16 }}>Uploaded Documents ({documents.length})</h3>
                {documents.length === 0 ? (
                    <p style={{ color: '#94a3b8' }}>No documents uploaded yet.</p>
                ) : (
                    <div style={{ overflowX: 'auto' }}>
                        <table className="documents-table">
                            <thead>
                                <tr>
                                    <th>File</th>
                                    <th>Type</th>
                                    <th>Size</th>
                                    <th>Chunks</th>
                                    <th>Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                {documents.map(doc => (
                                    <tr key={doc.id}>
                                        <td>{doc.filename}</td>
                                        <td>{doc.file_type.toUpperCase()}</td>
                                        <td>{formatSize(doc.file_size)}</td>
                                        <td>{doc.chunk_count}</td>
                                        <td><span className="table-badge">{doc.status}</span></td>
                                        <td>
                                            <button onClick={() => handleDelete(doc.id)} className="button-secondary" style={{ background: '#ef4444', color: 'white' }}>
                                                Delete
                                            </button>
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                )}
            </div>
        </div>
    );
}
