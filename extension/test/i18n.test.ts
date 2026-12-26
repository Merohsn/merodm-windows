import { afterEach, describe, expect, it } from 'vitest';
import en from '../static/_locales/en/messages.json';
import { getLanguage, isRtl, resolveLanguage, setLanguage, t } from '../src/shared/i18n';
import { normalizeState } from '../src/shared/settings';

describe('extension translations', () => {
  afterEach(() => {
    setLanguage('en');
  });

  it('has no empty messages', () => {
    for (const key of Object.keys(en) as Array<keyof typeof en>) {
      expect(en[key].message.trim(), key).not.toBe('');
    }
  });

  it('substitutes values in the English catalog', () => {
    setLanguage('en');
    expect(getLanguage()).toBe('en');
    expect(isRtl()).toBe(false);
    expect(t('sentMany', '3')).toBe('Sent 3 items to MeroDM');
    expect(t('captureMimeTypesHint', ['/', '-', '*'])).toBe('One per line. Entries ending in /, - or * are prefixes.');
  });

  it('follows the app language setting, falling back to English', () => {
    expect(resolveLanguage('en', 'ar-EG')).toBe('en');
    expect(resolveLanguage('ar', 'en-US')).toBe('en');
    expect(resolveLanguage('', 'ar-EG')).toBe('en');
    expect(resolveLanguage(undefined, undefined)).toBe('en');
  });

  it('preserves the app language in normalized extension state', () => {
    expect(normalizeState({ language: 'ar' }).language).toBe('ar');
    expect(normalizeState({ language: '' }).language).toBe('');
    expect(normalizeState({}).language).toBeUndefined();
  });
});
