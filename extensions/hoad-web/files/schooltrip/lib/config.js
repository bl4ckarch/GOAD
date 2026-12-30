// Read at request time from the environment. Defaults are empty so the build never fails.
export function ldapConfig() {
  return {
    url: process.env.LDAP_URL || '',
    baseDn: process.env.LDAP_BASE_DN || '',
    bindDn: process.env.LDAP_BIND_DN || '',
    bindPassword: process.env.LDAP_BIND_PASSWORD || '',
    domain: process.env.LDAP_DOMAIN || '',
  };
}
