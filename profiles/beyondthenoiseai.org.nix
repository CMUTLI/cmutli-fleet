{ inputs, ... }:

{
  imports = [
    ../modules/capabilities/nginx.nix
  ];

  # Beyond the Noise (CMUTLI/cmutli-beyondthenoiseai), a static Jekyll site
  # built by its release workflow. One certificate covers every name.
  security.acme.certs."beyondthenoiseai.org" = {
    email = "certificates@tli.cmu.edu";
    extraDomainNames = [
      "www.beyondthenoiseai.org"
      "beyondthenoiseai.com"
      "www.beyondthenoiseai.com"
    ];
  };

  services.nginx.virtualHosts."beyondthenoiseai.org" = {
    forceSSL = true;
    enableACME = true;
    root = "${inputs.beyondthenoiseai-site}";
  };

  # Redirect the other names to the .org permanently, keeping the path, in one
  # step from HTTP or HTTPS.
  services.nginx.virtualHosts."www.beyondthenoiseai.org" = {
    serverAliases = [
      "beyondthenoiseai.com"
      "www.beyondthenoiseai.com"
    ];
    addSSL = true;
    useACMEHost = "beyondthenoiseai.org";
    locations."/".return = "301 https://beyondthenoiseai.org$request_uri";
  };
}
