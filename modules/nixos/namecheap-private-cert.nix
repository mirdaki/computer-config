# DNS provider list and settings https://go-acme.github.io/lego/dns/
# Important! The IP address associated with the private domain is the tailscale IP address of the server you're connecting to

# Expects the acme module to have already run

{
  self,
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.namecheap-private-cert;
in
{
  options = {
    namecheap-private-cert.enable = lib.mkEnableOption "enable namecheap-private-cert module";

    namecheap-private-cert.domainName = lib.mkOption { type = lib.types.str; };
    namecheap-private-cert.credentialsFile = lib.mkOption { type = lib.types.str; };
    namecheap-private-cert.userFile = lib.mkOption { type = lib.types.str; };
  };

  config = lib.mkIf cfg.enable {
    security.acme = {
      certs.${cfg.domainName} = {
        domain = "*.${cfg.domainName}";
        dnsProvider = "namecheap";
        # TODO: Remove comment in the futre, now that dnsPropagationCheck was split into an authoritative and a recursive check
        # Ran into issues with the check never succeeding, even though the records were created
        # False fixed it then, but in other cases I needed true. Leaving it that way for now
        dnsAuthoritativePropagationCheck = true;
        credentialFiles = {
          "NAMECHEAP_API_KEY_FILE" = cfg.credentialsFile;
          "NAMECHEAP_API_USER_FILE" = cfg.userFile;
        };
      };
    };

    # So nginx can access the credentialsFile
    users.users.nginx.extraGroups = [ "acme" ];
  };
}
