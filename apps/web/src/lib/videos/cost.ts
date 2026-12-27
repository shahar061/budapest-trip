/** Apify's Instagram scraper charges per post it returns: $2.70 per 1,000 on its free plan. */
export const APIFY_POST_USD = 0.0027;

/** Stands in for a model call whose real cost never came back (a timeout, a missing usage field). */
const UNKNOWN_CALL_USD = 0.05;

/**
 * Adds up what one import spends on paid services, for the app's monthly cap. A call is counted at
 * a guess before it is made, so one that breaks midway still counts; `settle` puts in the real price.
 */
export class ImportCost {
  private readonly calls: number[] = [];

  get usd(): number {
    return this.calls.reduce((sum, usd) => sum + usd, 0);
  }

  start(guessUsd: number = UNKNOWN_CALL_USD): { settle: (usd: number | undefined) => void } {
    const i = this.calls.push(guessUsd) - 1;
    return {
      settle: (usd) => {
        if (usd !== undefined && Number.isFinite(usd) && usd >= 0) this.calls[i] = usd;
      },
    };
  }
}
