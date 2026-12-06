export type CapaianScope = "community" | "school";
export type CapaianMode = "baseline" | "longitudinal";
export type DisplayMode = "pct" | "count";
export type SubjectAreaKey = "literasi" | "numerasi";

export type SesBucketKey =
  | "atas"
  | "menengah_atas"
  | "menengah"
  | "menengah_bawah"
  | "bawah"
  | "belum_ditentukan";

export type GenderBucketKey = "P" | "L" | "belum_ditentukan";

export type ClassGroupKey =
  | "kelas_1_2"
  | "kelas_3_4"
  | "kelas_5_6"
  | "kelas_7_9"
  | "lainnya";

export type DivergingDimension =
  | "kabupaten"
  | "sekolah"
  | "kelas_grup"
  | "rombel"
  | "gender"
  | "ses";

export type TrajectoryFilterKey =
  | "all"
  | "up"
  | "stay_min"
  | "stay_other"
  | "down"
  | "prioritas"
  | `level:${number}`;

export interface CapaianLevelDef {
  id: string;
  levelNumber: number;
  passingThreshold: number | null;
  learningObjective: string | null;
}

export interface CapaianLevelScaleItem {
  levelNumber: number;
  shortLabel: string;
  label: string;
  subtitle: string | null;
  description: string;
  color: string;
  textOnFill: "#102e50" | "#FFFFFF";
}

export interface ThresholdOption {
  value: number;
  leftMax: number;
  label: string;
}

export interface CapaianCategoryMeta {
  id: string;
  name: string;
  subjectArea: SubjectAreaKey;
  levels: CapaianLevelDef[];
  sessionCount: number;
}

export interface StudentPhaseBestRow {
  studentId: string;
  studentName: string;
  studentUsername: string;
  nisn: string | null;
  gender: string | null;
  sesClass: string | null;
  schoolId: string;
  schoolName: string;
  schoolCity: string | null;
  classId: string | null;
  className: string | null;
  grade: number | null;
  phase: string;
  bestLevelNumber: number;
  completedAt: string | null;
}

export interface PairedStudentRecord {
  studentId: string;
  realName: string;
  nisn: string | null;
  anonCode: string;
  schoolId: string;
  schoolName: string;
  cityKey: string;
  cityLabel: string;
  classId: string | null;
  rombelLabel: string;
  grade: number | null;
  classGroupKey: ClassGroupKey;
  classGroupLabel: string;
  genderKey: GenderBucketKey;
  genderLabel: string;
  sesKey: SesBucketKey;
  sesLabel: string;
  sesShortLabel: string;
  t1: number | null;
  t2: number | null;
  diff: number | null;
  cohortStatus: "matched" | "only_phase1" | "only_phase2";
}

export interface PairedDatasetResult {
  mode: CapaianMode;
  phase1: string | null;
  phase2: string | null;
  records: PairedStudentRecord[];
  matchedCount: number;
  onlyPhase1Count: number;
  onlyPhase2Count: number;
}

export interface CapaianFilterState {
  cityKey: string;
  schoolId: string;
  classGroupKey: string;
  classId: string;
  genderKey: string;
  sesKey: string;
}

export interface SankeyFlow {
  from: number;
  to: number;
  count: number;
}

export interface CapaianStats {
  mode: CapaianMode;
  totalScoped: number;
  matchedCount: number;
  onlyPhase1Count: number;
  onlyPhase2Count: number;
  minLevel: number;
  maxLevel: number;
  thresholdLevel: number;
  t1Counts: Record<number, number>;
  t2Counts: Record<number, number>;
  flows: SankeyFlow[];
  meanT1: number;
  meanT2: number | null;
  deltaMean: number | null;
  t1ReachCount: number;
  t2ReachCount: number | null;
  t1ReachPct: number;
  t2ReachPct: number | null;
  deltaReachPct: number | null;
  deltaReachCount: number | null;
  kpiReach1Level: number | null;
  kpiReach1T1Count: number;
  kpiReach1T2Count: number | null;
  kpiReach1T1Pct: number;
  kpiReach1T2Pct: number | null;
  kpiReach2Level: number | null;
  kpiReach2T1Count: number;
  kpiReach2T2Count: number | null;
  kpiReach2T1Pct: number;
  kpiReach2T2Pct: number | null;
  up: number;
  stayMin: number;
  stayOther: number;
  down: number;
  priorityCount: number;
}

export interface DivergingRow {
  id: string;
  filterKey: keyof CapaianFilterState | null;
  label: string;
  isSummary: boolean;
  stats: CapaianStats;
}

export interface DivergingChartData {
  rows: DivergingRow[];
  showingTop10Schools: boolean;
  totalSchoolsCount: number;
}

export interface EquityItem {
  id: string;
  label: string;
  color: string;
  stats: CapaianStats;
}

export interface EquitySection {
  title: string;
  items: EquityItem[];
}

export interface ReflectiveNotes {
  gainText: string;
  focusText: string;
  equityText: string;
  hasPriority: boolean;
  priorityCount: number;
}

export interface CapaianDatasetPayload {
  categoryId: string;
  categoryName: string;
  subjectArea: SubjectAreaKey;
  levels: CapaianLevelDef[];
  phases: string[];
  rows: StudentPhaseBestRow[];
  source: "rpc" | "fallback";
}

export interface CapaianInitialPayload {
  scope: CapaianScope;
  tenantId: string;
  tenantName: string;
  categories: CapaianCategoryMeta[];
  initialDataset: CapaianDatasetPayload | null;
}

export const DEFAULT_CAPAIAN_FILTERS: CapaianFilterState = {
  cityKey: "all",
  schoolId: "all",
  classGroupKey: "all",
  classId: "all",
  genderKey: "all",
  sesKey: "all",
};
