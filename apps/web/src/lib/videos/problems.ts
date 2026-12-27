/**
 * What an import's `error` column can say. Hebrew is what is stored, and what the Hebrew mobile app
 * shows; the website finds the key by the stored text and shows `imports.problem.<key>` in its own
 * language. So a text changed here no longer translates for the imports that kept the old one.
 */
export const IMPORT_PROBLEMS = {
  download: "לא הצלחנו לקרוא את הסרטון מהקישור. ייתכן שהוא פרטי או לא זמין. אפשר להעתיק את הכיתוב של הפוסט ולהדביק אותו כייבוא חדש.",
  tooLarge: "הסרטון גדול מדי (עד 45MB). נסו סרטון קצר יותר.",
  /** On a "ready" import: places came from the caption only. */
  captionOnly: "לא הצלחנו לקרוא את הסרטון, אז המקומות נמצאו רק מהכיתוב של הפוסט.",
  /** The same, for when video downloads are switched off. */
  captionByChoice: "המקומות נמצאו מהכיתוב של הפוסט, לא מהסרטון עצמו.",
  noCaption: "לא מצאנו כיתוב בפוסט הזה. אפשר להעתיק טקסט מהפוסט ולהדביק אותו כייבוא חדש.",
  extract: "לא הצלחנו לנתח את הסרטון. נסו שוב בעוד רגע.",
  extractText: "לא הצלחנו לנתח את הטקסט. נסו שוב בעוד רגע.",
  /** A failed article shows a paste box under its message. */
  articleUnreadable: "לא הצלחנו לקרוא את הכתבה. כנראה שהיא מאחורי חומת תשלום, דורשת התחברות או נטענת רק בדפדפן. פתחו אותה, העתיקו את הטקסט והדביקו כאן.",
  articleUnreachable: "לא הצלחנו לפתוח את הקישור. בדקו שהוא נכון, או העתיקו את הטקסט מהדף והדביקו כאן.",
  articleNotHtml: "הקישור הוא לא דף אינטרנט (אולי קובץ או תמונה). העתיקו את הטקסט והדביקו כאן.",
} as const;

export type ImportProblem = keyof typeof IMPORT_PROBLEMS;

export function problemOf(stored: string): ImportProblem | null {
  return (Object.keys(IMPORT_PROBLEMS) as ImportProblem[]).find((k) => IMPORT_PROBLEMS[k] === stored) ?? null;
}
