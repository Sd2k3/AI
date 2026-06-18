import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext';
import Navbar from './components/Navbar';
import Login from './components/Login';
import Register from './components/Register';
import ChatInterface from './components/ChatInterface';
import FileUpload from './components/FileUpload';
import Dashboard from './components/Dashboard';

function ProtectedRoute({ children }) {
    const { user, loading } = useAuth();
    if (loading) return <div className="page-content" style={{ textAlign: 'center', marginTop: 120 }}>Loading...</div>;
    return user ? children : <Navigate to="/login" />;
}

function AppRoutes() {
    const { user } = useAuth();
    return (
        <div className="app-shell">
            <Navbar />
            <main className="page-content">
                <Routes>
                    <Route path="/login" element={user ? <Navigate to="/chat" /> : <Login />} />
                    <Route path="/register" element={user ? <Navigate to="/chat" /> : <Register />} />
                    <Route path="/chat" element={<ProtectedRoute><ChatInterface /></ProtectedRoute>} />
                    <Route path="/upload" element={<ProtectedRoute><FileUpload /></ProtectedRoute>} />
                    <Route path="/dashboard" element={<ProtectedRoute><Dashboard /></ProtectedRoute>} />
                    <Route path="/" element={<Navigate to={user ? "/chat" : "/login"} />} />
                </Routes>
            </main>
        </div>
    );
}

export default function App() {
    return (
        <Router>
            <AuthProvider>
                <AppRoutes />
            </AuthProvider>
        </Router>
    );
}
