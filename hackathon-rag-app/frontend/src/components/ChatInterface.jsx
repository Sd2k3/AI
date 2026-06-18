import React, { useState, useRef, useEffect } from 'react';
import { chatAPI } from '../services/api';
import ReactMarkdown from 'react-markdown';

export default function ChatInterface() {
    const [messages, setMessages] = useState([]);
    const [input, setInput] = useState('');
    const [loading, setLoading] = useState(false);
    const [mode, setMode] = useState('agent');
    const messagesEnd = useRef(null);

    useEffect(() => { messagesEnd.current?.scrollIntoView({ behavior: 'smooth' }); }, [messages]);

    const sendMessage = async (e) => {
        e.preventDefault();
        if (!input.trim()) return;
        const userMsg = { role: 'user', content: input };
        setMessages(prev => [...prev, userMsg]);
        setInput('');
        setLoading(true);
        try {
            const res = await chatAPI.ask(input, mode);
            const aiMsg = {
                role: 'assistant',
                content: res.data.answer,
                sources: res.data.sources,
                time: res.data.response_time_ms,
                steps: res.data.reasoning_steps
            };
            setMessages(prev => [...prev, aiMsg]);
        } catch (err) {
            setMessages(prev => [...prev, { role: 'assistant', content: 'Error: Could not get response.' }]);
        }
        setLoading(false);
    };

    return (
        <div className="chat-page">
            <div className="chat-card glow-card">
                <div className="page-header">
                    <div>
                        <h2 className="section-title">Chat</h2>
                        <p className="section-subtitle">Ask questions from your uploaded documents in RAG or Agent mode.</p>
                    </div>
                    <div className="chat-actions">
                        <span className="status-pill">Mode: {mode === 'agent' ? 'Agent Mode (Smart)' : 'RAG Mode (Fast)'}</span>
                        <select value={mode} onChange={e => setMode(e.target.value)} className="input-field" style={{ width: '220px' }}>
                            <option value="rag">RAG Mode (Fast)</option>
                            <option value="agent">Agent Mode (Smart)</option>
                        </select>
                    </div>
                </div>
                <div className="chat-window">
                    {messages.length === 0 && <p style={{ textAlign: 'center', color: '#94a3b8', marginTop: 140 }}>Upload documents and start asking questions.</p>}
                    {messages.map((msg, index) => (
                        <div key={index} className={`chat-message chat-message--${msg.role}`}>
                            <div className="chat-bubble">
                                {msg.role === 'assistant' ? <ReactMarkdown>{msg.content}</ReactMarkdown> : <p style={{ margin: 0 }}>{msg.content}</p>}
                                {(msg.sources && msg.sources.length > 0) && (
                                    <div className="chat-meta">Sources: {msg.sources.join(', ')}</div>
                                )}
                                {msg.time && <div className="chat-meta">Response time: {msg.time}ms</div>}
                                {msg.steps && msg.steps.length > 0 && (
                                    <details className="chat-meta" style={{ marginTop: 8 }}>
                                        <summary>Agent reasoning ({msg.steps.length} steps)</summary>
                                        {msg.steps.map((step, i) => (
                                            <div key={i} style={{ marginTop: 8 }}><strong>{step.tool}</strong>: {step.output?.substring(0, 160)}...</div>
                                        ))}
                                    </details>
                                )}
                            </div>
                        </div>
                    ))}
                    {loading && <div style={{ textAlign: 'center', color: '#94a3b8', padding: 20 }}>Thinking...</div>}
                    <div ref={messagesEnd} />
                </div>
                <form onSubmit={sendMessage} className="chat-input-bar">
                    <div className="chat-input">
                        <input value={input} onChange={e => setInput(e.target.value)}
                            placeholder="Ask a question about your documents..." />
                    </div>
                    <button type="submit" disabled={loading} className="button-primary">Send</button>
                </form>
            </div>
        </div>
    );
}
