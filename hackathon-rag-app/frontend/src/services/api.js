import axios from 'axios';

const hostname = typeof window !== 'undefined' && window.location && window.location.hostname ? window.location.hostname : 'localhost';
const API_BASE = `http://${hostname}:8000`;
const api = axios.create({ baseURL: API_BASE });

api.interceptors.request.use((config) => {
    const token = localStorage.getItem('token');
    if (token) config.headers.Authorization = `Bearer `+token;
    return config;
});

export const authAPI = {
    register: (data) => api.post('/auth/register', data),
    login: (data) => api.post('/auth/login', data),
    getMe: () => api.get('/auth/me'),
};

export const docsAPI = {
    upload: (file) => {
        const formData = new FormData();
        formData.append('file', file);
        return api.post('/documents/upload', formData, {
            headers: { 'Content-Type': 'multipart/form-data' }
        });
    },
    list: () => api.get('/documents/list'),
    remove: (id) => api.delete('/documents/'+id),
};

export const chatAPI = {
    ask: (question, mode) => api.post('/chat/ask', { question, mode: mode || 'rag' }),
    history: () => api.get('/chat/history'),
};

export const analyticsAPI = {
    summary: () => api.get('/analytics/summary'),
};

export default api;
