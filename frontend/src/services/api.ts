import axios from 'axios';
import type {
  LoginRequest, AuthUser, Order, CreateOrderRequest, PagedResult,
  TimeEntry, CreateTimeEntryRequest, TimerSession, Activity, SubActivity,
  AnalyticsFilter, DashboardOverview, ActivityTimeBreakdown,
  OrderEffortSummary, AgentProductivity, DailyTrend, BottleneckActivity,
  AiQueryRequest, AiQueryResponse,
  AppUser, FieldEngineer, HoldReason
} from '../types';

const BASE_URL = import.meta.env.VITE_API_URL || 'https://localhost:7050/api';

const api = axios.create({ baseURL: BASE_URL, withCredentials: true });

// Attach JWT on every request
api.interceptors.request.use(config => {
  const stored = localStorage.getItem('auth_user');
  if (stored) {
    const user: AuthUser = JSON.parse(stored);
    config.headers.Authorization = `Bearer ${user.token}`;
  }
  return config;
});

// Redirect to login on 401
api.interceptors.response.use(
  res => res,
  err => {
    if (err.response?.status === 401) {
      localStorage.removeItem('auth_user');
      window.location.href = '/login';
    }
    return Promise.reject(err);
  }
);

// ─── Auth ─────────────────────────────────────────────────────────────────────
export const authApi = {
  login: (data: LoginRequest) => api.post<AuthUser>('/auth/login', data),
  me: () => api.get('/auth/me'),
};

// ─── Orders ───────────────────────────────────────────────────────────────────
export const ordersApi = {
  getAll: (params?: { page?: number; pageSize?: number; search?: string; status?: string; region?: string; priority?: number; objective?: number; visitType?: number; agentId?: number }) =>
    api.get<PagedResult<Order>>('/orders', { params }),
  getMyOrders: () => api.get<Order[]>('/orders/my-orders'),
  getById: (id: number) => api.get<Order>(`/orders/${id}`),
  create: (data: CreateOrderRequest) => api.post<Order>('/orders', data),
  update: (id: number, data: CreateOrderRequest) => api.put<Order>(`/orders/${id}`, data),
  delete: (id: number) => api.delete(`/orders/${id}`),
  relaunch: (id: number, status: string) => api.post<Order>(`/orders/${id}/relaunch`, { status }),
  hold: (id: number, onHoldDateTime: string, holdReasonId?: number) =>
    api.post<Order>(`/orders/${id}/hold`, { onHoldDateTime, holdReasonID: holdReasonId }),
  release: (id: number, status: string, releaseDateTime: string) =>
    api.post<Order>(`/orders/${id}/release`, { status, releaseDateTime }),
};

// ─── Time Entries & Timer ─────────────────────────────────────────────────────
export const timeEntriesApi = {
  getActivities: () => api.get<Activity[]>('/time-entries/activities'),
  getAll: (params?: { orderId?: number; from?: string; to?: string }) =>
    api.get<TimeEntry[]>('/time-entries', { params }),
  getWeekly: (weekStart?: string) => api.get('/time-entries/weekly', { params: { weekStart } }),
  create: (data: CreateTimeEntryRequest) => api.post<TimeEntry>('/time-entries', data),
  update: (id: number, data: CreateTimeEntryRequest & { editReason: string }) =>
    api.put<TimeEntry>(`/time-entries/${id}`, data),
  delete: (id: number) => api.delete(`/time-entries/${id}`),
  // Timer
  getActiveTimers: () => api.get<TimerSession[]>('/time-entries/timer/active'),
  startTimer: (data: { orderID: number; activityID: number; subActivityID?: number }) =>
    api.post<TimerSession>('/time-entries/timer/start', data),
  pauseTimer: (sessionId: number) =>
    api.post<TimerSession>(`/time-entries/timer/${sessionId}/pause`),
  resumeTimer: (sessionId: number) =>
    api.post<TimerSession>(`/time-entries/timer/${sessionId}/resume`),
  stopTimer: (sessionId: number, data: { notes?: string; workDescription?: string }) =>
    api.post<TimeEntry>(`/time-entries/timer/${sessionId}/stop`, data),
  discardTimer: (sessionId: number) =>
    api.delete(`/time-entries/timer/${sessionId}`),
};

// ─── Analytics ───────────────────────────────────────────────────────────────
export const analyticsApi = {
  getOverview: (filter: AnalyticsFilter) =>
    api.get<DashboardOverview>('/analytics/overview', { params: filter }),
  getTimeByActivity: (filter: AnalyticsFilter) =>
    api.get<ActivityTimeBreakdown[]>('/analytics/time-by-activity', { params: filter }),
  getHighEffortOrders: (filter: AnalyticsFilter, top = 10) =>
    api.get<OrderEffortSummary[]>('/analytics/high-effort-orders', { params: { ...filter, top } }),
  getAgentProductivity: (filter: AnalyticsFilter) =>
    api.get<AgentProductivity[]>('/analytics/agent-productivity', { params: filter }),
  getDailyTrends: (filter: AnalyticsFilter) =>
    api.get<DailyTrend[]>('/analytics/daily-trends', { params: filter }),
  getBottlenecks: (filter: AnalyticsFilter) =>
    api.get<BottleneckActivity[]>('/analytics/bottlenecks', { params: filter }),
};

export const aiApi = {
  ask: (data: AiQueryRequest) => api.post<AiQueryResponse>('/ai/query', data),
};

// ─── Admin ────────────────────────────────────────────────────────────────────
export const adminApi = {
  getUsers: () => api.get<AppUser[]>('/admin/users'),
  getUsersForLss: async () => {
    try {
      return await api.get<AppUser[]>('/users');
    } catch {
      return api.get<AppUser[]>('/admin/users');
    }
  },
  createUser: (data: Partial<AppUser> & { password: string }) =>
    api.post<AppUser>('/admin/users', data),
  updateUser: (id: number, data: Partial<AppUser>) =>
    api.put<AppUser>(`/admin/users/${id}`, data),
  deleteUser: (id: number) => api.delete(`/admin/users/${id}`),
  getActivities: () => api.get<Activity[]>('/admin/activities'),
  createActivity: (data: { name: string; description?: string; displayOrder: number }) =>
    api.post<Activity>('/admin/activities', data),
  updateActivity: (id: number, data: { name: string; description?: string; displayOrder: number }) =>
    api.put<Activity>(`/admin/activities/${id}`, data),
  toggleActivity: (id: number, isActive: boolean) =>
    api.patch(`/admin/activities/${id}/toggle`, null, { params: { isActive } }),
  getSubActivities: () => api.get<SubActivity[]>('/admin/subactivities'),
  createSubActivity: (data: { name: string; description?: string; displayOrder: number }) =>
    api.post<SubActivity>('/admin/subactivities', data),
  updateSubActivity: (id: number, data: { name: string; description?: string; displayOrder: number }) =>
    api.put<SubActivity>(`/admin/subactivities/${id}`, data),
  toggleSubActivity: (id: number, isActive: boolean) =>
    api.patch(`/admin/subactivities/${id}/toggle`, null, { params: { isActive } }),
  deleteSubActivity: (id: number) =>
    api.delete(`/admin/subactivities/${id}`),
  exportOrders: async (params?: { status?: string; region?: string }) => {
    const response = await api.get('/admin/export/orders', {
      params,
      responseType: 'blob',
    });
    const url = URL.createObjectURL(new Blob([response.data]));
    const a = document.createElement('a');
    a.href = url;
    a.download = `orders-export-${new Date().toISOString().slice(0, 10)}.xlsx`;
    document.body.appendChild(a);
    a.click();
    a.remove();
    URL.revokeObjectURL(url);
  },
};

export default api;

// ─── Sub Activities (public – used by TimeEntry page) ─────────────────────────
export const subActivitiesApi = {
  getActive: () => api.get<SubActivity[]>('/time-entries/subactivities'),
};

// ─── Field Engineers ─────────────────────────────────────────────────────────
export const fieldEngineersApi = {
  getAll: () => api.get<FieldEngineer[]>('/fieldengineers'),
  getByUserId: () => api.get<FieldEngineer[]>(`/fieldengineers/GetByUserIdAsync`),
  getById: (id: number) => api.get<FieldEngineer>(`/fieldengineers/${id}`),
  create: (data: Omit<FieldEngineer, 'fieldEngineerID' | 'isActive' | 'createdAt'>) =>
    api.post<FieldEngineer>('/fieldengineers', data),
  update: (id: number, data: Partial<FieldEngineer>) =>
    api.put<FieldEngineer>(`/fieldengineers/${id}`, data),
  toggle: (id: number, isActive: boolean) =>
    api.patch(`/fieldengineers/${id}/toggle`, null, { params: { isActive } }),
  delete: (id: number) => api.delete(`/fieldengineers/${id}`),
};

// ─── Hold Reasons ─────────────────────────────────────────────────────────────
export const holdReasonsApi = {
  getAll: (includeInactive = false) =>
    api.get<HoldReason[]>('/holdreasons', { params: { includeInactive } }),
  create: (data: { name: string; description?: string }) =>
    api.post<HoldReason>('/holdreasons', data),
  update: (id: number, data: { name: string; description?: string }) =>
    api.put<HoldReason>(`/holdreasons/${id}`, data),
  toggle: (id: number, isActive: boolean) =>
    api.patch(`/holdreasons/${id}/toggle`, null, { params: { isActive } }),
  delete: (id: number) => api.delete(`/holdreasons/${id}`),
};
