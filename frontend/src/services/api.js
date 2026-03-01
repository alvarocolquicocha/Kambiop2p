import axios from 'axios';

const isLocal = process.env.NODE_ENV === 'development';

const DISPUTES_API_BASE_URL = isLocal ? 'http://localhost:3007/dev' : process.env.REACT_APP_DISPUTES_API_URL || '/api/disputes';
const MARKET_API_BASE_URL = isLocal ? 'http://localhost:3003/dev' : process.env.REACT_APP_MARKET_API_URL || '/api/market';
const TRANSACTIONS_API_BASE_URL = isLocal ? 'http://localhost:3005/dev' : process.env.REACT_APP_TRANSACTIONS_API_URL || '/api/transactions';
const USERS_API_BASE_URL = isLocal ? 'http://localhost:3001/dev' : process.env.REACT_APP_USERS_API_URL || '/api/users';

export const disputesApi = axios.create({ baseURL: DISPUTES_API_BASE_URL, headers: { 'Content-Type': 'application/json', }, });
export const marketApi = axios.create({ baseURL: MARKET_API_BASE_URL, headers: { 'Content-Type': 'application/json', }, });
export const transactionsApi = axios.create({ baseURL: TRANSACTIONS_API_BASE_URL, headers: { 'Content-Type': 'application/json', }, });
export const usersApi = axios.create({ baseURL: USERS_API_BASE_URL, headers: { 'Content-Type': 'application/json', }, });

// Group the instances that require auth
const authenticatedServices = [transactionsApi, disputesApi];

// Apply the interceptor to all of them at once
authenticatedServices.forEach((instance) => {
  instance.interceptors.request.use((config) => {
    const token = localStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  });
});