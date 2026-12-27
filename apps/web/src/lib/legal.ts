/**
 * Who is behind the app, as the privacy policy and the account deletion page name them. Both stores
 * require a name and a contact. The app's own name comes from messages/*.json ("app.name") and must
 * match the store listing.
 */
export const DEVELOPER_NAME: string | null = "Shahar Cohen";
export const CONTACT_EMAIL: string | null = "tripalm.app@gmail.com";

/** When the policy's text last changed. Update it with every change to the text. */
export const POLICY_DATE = "2026-12-27";

/** The same for the terms of use. The mobile app asks everyone to agree again when its termsVersion changes. */
export const TERMS_DATE = "2026-12-27";

/** The app's store pages. While both are null the home page says the apps are coming soon. */
export const APP_STORE_URL: string | null = null;
export const GOOGLE_PLAY_URL: string | null = null;
