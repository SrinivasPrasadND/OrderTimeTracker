// ─── Auth ────────────────────────────────────────────────────────────────────
export interface LoginRequest { email: string; password: string; }

export interface AuthUser {
  token: string;
  fullName: string;
  email: string;
  role: 'Agent' | 'Manager' | 'Admin';
  userID: number;
  employeeID: string;
}

// ─── Orders ──────────────────────────────────────────────────────────────────
export type OrderStatus =
  | 'Active' | 'In Progress' | 'Confirmed' | 'Tentative' | 'Completed' | 'On Hold' | 'Cancelled'
  | 'Confirmed Site Visit' | 'Confirmed Site Visit – Agenda to be sent'
  | 'Office based' | 'Out of Office' | 'Preplanning Site Visit'
  | 'Report Writing' | 'Schedule Local Visits' | 'Tentative Site Visit'
  | 'Training' | 'Travel';

export const OrderPriority = {
  High:   1,
  Medium: 2,
  Low:    3,
} as const;

export type OrderPriority = typeof OrderPriority[keyof typeof OrderPriority];

export const PRIORITY_LABEL: Record<OrderPriority, string> = {
  [OrderPriority.High]:   'High',
  [OrderPriority.Medium]: 'Medium',
  [OrderPriority.Low]:    'Low',
};

export const PRIORITY_COLOR: Record<OrderPriority, string> = {
  [OrderPriority.High]:   'text-red-600',
  [OrderPriority.Medium]: 'text-amber-600',
  [OrderPriority.Low]:    'text-emerald-600',
};

// 0=A … 5=F — matches backend OrderObjective enum
export const OrderObjective = {
  A: 0, B: 1, C: 2, D: 3, E: 4, F: 5,
} as const;
export type OrderObjective = typeof OrderObjective[keyof typeof OrderObjective];

// VisitType — matches backend VisitType enum
export const OrderVisitType = {
  Loss:                   0,
  Prospect:               1,
  PredisposedPDL:         2,
  Baseline:               3,
  RecurringVisit:         4,
  SpecialtyIndustryVisit: 5,
  RiskImprovement:        6,
  Special:                7,
  Project:                8,
} as const;
export type OrderVisitType = typeof OrderVisitType[keyof typeof OrderVisitType];

export const VISIT_TYPE_LABEL: Record<OrderVisitType, string> = {
  [OrderVisitType.Loss]:                   'Loss',
  [OrderVisitType.Prospect]:               'Prospect',
  [OrderVisitType.PredisposedPDL]:         'Predisposed (PDL)',
  [OrderVisitType.Baseline]:               'Baseline',
  [OrderVisitType.RecurringVisit]:         'Recurring Visit',
  [OrderVisitType.SpecialtyIndustryVisit]: 'Specialty Industry Visit',
  [OrderVisitType.RiskImprovement]:        'Risk Improvement',
  [OrderVisitType.Special]:                'Special',
  [OrderVisitType.Project]:                'Project',
};

export const VISIT_TYPE_OPTIONS = Object.entries(VISIT_TYPE_LABEL).map(
  ([v, label]) => ({ value: Number(v) as OrderVisitType, label })
);

export interface Order {
  orderID: number;
  orderNumber: string;
  agentID: number;
  agentName: string;
  clientName: string;
  location?: string;
  region?: string;
  visitType?: OrderVisitType;
  dueDate: string;
  scheduledDate?: string;
  status: OrderStatus;
  priority?: OrderPriority;
  notes?: string;
  createdAt: string;
  updatedAt: string;
  totalTimeMinutes: number;
  tiv?: number;
  relaunchedCount: number;
  objective?: OrderObjective;
  onHoldDateTime?: string;
  holdReasonID?: number;
  holdReasonName?: string;
  holdReasonDescription?: string;
  feId?: number;
  feName?: string;
}

export interface CreateOrderRequest {
  orderNumber?: string;
  clientName: string;
  location?: string;
  region?: string;
  visitType?: OrderVisitType;
  dueDate: string;
  scheduledDate?: string;
  status: OrderStatus;
  priority?: OrderPriority;
  notes?: string;
  tiv?: number;
  relaunchedCount?: number;
  objective?: OrderObjective;
  feId?: number;
}

export interface PagedResult<T> {
  items: T[];
  totalCount: number;
  page: number;
  pageSize: number;
  totalPages: number;
}

// ─── Activities & Time Entries ───────────────────────────────────────────────
export interface SubActivity {
  subActivityID: number;
  activityID?: number;   // nullable – no longer linked to activity
  name: string;
  description?: string;
  isActive: boolean;
  displayOrder: number;
}

export interface Activity {
  activityID: number;
  name: string;
  description?: string;
  isActive: boolean;
  displayOrder: number;
}

export interface TimeEntry {
  entryID: number;
  orderID: number;
  orderNumber: string;
  agentID: number;
  agentName: string;
  activityID: number;
  activityName: string;
  subActivityID?: number;
  subActivityName?: string;
  workDescription?: string;
  entryDate: string;
  startTime: string;
  stopTime?: string;
  durationMinutes?: number;
  isPaused: boolean;
  pauseReason?: string;
  totalPausedMins: number;
  notes?: string;
  isEdited: boolean;
  editReason?: string;
  createdAt: string;
  updatedAt: string;
  clientName: string;
}

export interface CreateTimeEntryRequest {
  orderID: number;
  activityID: number;
  subActivityID?: number;
  workDescription?: string;
  entryDate: string;
  startTime: string;
  stopTime?: string;
  durationMinutes?: number;
  notes?: string;
}

export interface TimerSession {
  sessionID: number;
  agentID: number;
  orderID: number;
  orderNumber: string;
  activityID: number;
  activityName: string;
  subActivityID?: number;
  subActivityName?: string;
  startedAt: string;
  pausedAt?: string;
  status: 'Running' | 'Paused';
  pauseReason?: string;
  accumulatedPausedSeconds: number;
}

// ─── Analytics ───────────────────────────────────────────────────────────────
export interface AnalyticsFilter {
  fromDate?: string;
  toDate?: string;
  agentID?: number;
  activityID?: number;
  region?: string;
  visitType?: number;
}

export interface DashboardOverview {
  totalOrders: number;
  activeOrders: number;
  completedOrders: number;
  onHoldOrders: number;
  totalAgents: number;
  totalTimeMinutes: number;
  totalEntries: number;
  avgTimePerOrderMinutes: number;
}

export interface ActivityTimeBreakdown {
  activityName: string;
  totalMinutes: number;
  entryCount: number;
  avgMinutes: number;
  percentage: number;
}

export interface OrderEffortSummary {
  orderID: number;
  orderNumber: string;
  clientName: string;
  agentName: string;
  region?: string;
  visitType?: number;
  totalMinutes: number;
  entryCount: number;
  status: string;
}

export interface AgentProductivity {
  agentID: number;
  agentName: string;
  orderCount: number;
  totalMinutes: number;
  entryCount: number;
  avgMinutesPerOrder: number;
}

export interface DailyTrend {
  date: string;
  totalMinutes: number;
  entryCount: number;
  orderCount: number;
}

export interface BottleneckActivity {
  activityName: string;
  medianMinutes: number;
  stdDevMinutes: number;
  entryCount: number;
  maxMinutes: number;
}

export interface AiQueryRequest {
  question: string;
  context?: Record<string, unknown>;
}

export interface AiQueryResponse {
  question: string;
  sql: string;
  columns: string[];
  rows: unknown[][];
  row_count: number;
  execution_ms: number;
  natural_language_response: string;
}

// ─── Admin / Users ───────────────────────────────────────────────────────────
export interface AppUser {
  userID: number;
  employeeID: string;
  fullName: string;
  email: string;
  role: 'Agent' | 'Manager' | 'Admin';
  department?: string;
  isActive: boolean;
  createdAt: string;
  lastLoginAt?: string;
}

// ─── Field Engineers ─────────────────────────────────────────────────────────
export interface FieldEngineer {
  fieldEngineerID: number;
  name: string;
  email?: string;
  phone?: string;
  region?: string;
  agentName?: string;
  notes?: string;
  isActive: boolean;
  createdAt: string;
}

// ─── Hold Reasons ─────────────────────────────────────────────────────────────
export interface HoldReason {
  holdReasonID: number;
  name: string;
  description?: string;
  isActive: boolean;
  createdAt: string;
}
