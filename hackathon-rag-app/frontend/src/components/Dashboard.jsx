import React, { useState, useEffect } from 'react';
import { analyticsAPI, chatAPI } from '../services/api';

export default function Dashboard() {
    const [stats, setStats] = useState(null);
    const [recentChats, setRecentChats] = useState([]);

    useEffect(() => {
        analyticsAPI.summary().then(res => setStats(res.data)).catch(console.error);
        chatAPI.history().then(res => setRecentChats(res.data.history?.slice(0, 10) || [])).catch(console.error);
    }, []);

    return (
        <div className="dashboard-page">
            <div className="dashboard-card glow-card">
                <div className="page-header">
                    <div>
                        <h2 className="section-title">Insights Dashboard</h2>
                        <p className="section-subtitle">Track queries, documents, and usage trends from one unified view.</p>
                    </div>
                    <span className="status-pill">Live analytics enabled</span>
                </div>
                {stats ? (
                    <div className="dashboard-grid">
                        <div className="stat-card">
                            <div className="stat-card__value">{stats.total_queries}</div>
                            <div>Total Queries</div>
                        </div>
                        <div className="stat-card">
                            <div className="stat-card__value">{stats.total_documents}</div>
                            <div>Documents</div>
                        </div>
                        <div className="stat-card">
                            <div className="stat-card__value">{stats.total_users}</div>
                            <div>Users</div>
                        </div>
                        <div className="stat-card">
                            <div className="stat-card__value">{stats.total_chunks}</div>
                            <div>Vector Chunks</div>
                        </div>
                    </div>
                ) : (
                    <p style={{ color: '#94a3b8' }}>Loading analytics...</p>
                )}
                <div style={{ marginTop: 32 }}>
                    <h3 style={{ marginBottom: 18 }}>Recent Conversations</h3>
                    {recentChats.length === 0 ? (
                        <p style={{ color: '#94a3b8' }}>No conversations available yet.</p>
                    ) : (
                        <div className="recent-list">
                            {recentChats.map((chat, i) => (
                                <div key={i} className="recent-item">
                                    <div className="recent-item__meta"><span>Query</span><span>{new Date(chat.created_at).toLocaleString()}</span></div>
                                    <div style={{ fontWeight: 700, fontSize: '1rem', color: '#f8fafc' }}>{chat.query}</div>
                                    <div style={{ marginTop: 10, color: '#cbd5e1' }}>{chat.response?.substring(0, 160)}...</div>
                                    <div className="recent-item__meta" style={{ marginTop: 12 }}>
                                        <span>{chat.response_time}ms</span>
                                        <span>{chat.source || 'source unavailable'}</span>
                                    </div>
                                </div>
                            ))}
                        </div>
                    )}
                </div>
            </div>
        </div>
    );
}
