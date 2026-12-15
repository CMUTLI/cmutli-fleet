{ ... }:

let
  # The CMU Web home page (cmu-web/cmu-web.github.io), on GitHub Pages.
  origin = "cmu-web.github.io";
in
{
  imports = [
    ../modules/capabilities/nginx.nix
  ];

  security.acme.certs."cmu-web.andrew.cmu.edu".email = "certificates@tli.cmu.edu";

  # GitHub Pages' fixed addresses (docs.github.com, "Managing a custom domain
  # for your GitHub Pages site"). Nginx resolves a hostname only as it starts,
  # and doesn't start, for any site on the host, when that fails.
  services.nginx.upstreams.github-pages.servers = {
    "185.199.108.153:443" = { };
    "185.199.109.153:443" = { };
    "185.199.110.153:443" = { };
    "185.199.111.153:443" = { };
  };

  # Proxy the site from GitHub Pages. Its repository rebuilds it every hour
  # from the projects' own repositories, and the other CMU Web sites read its
  # projects.json, so a pinned copy here would go stale.
  services.nginx.virtualHosts."cmu-web.andrew.cmu.edu" = {
    forceSSL = true;
    enableACME = true;
    locations."/" = {
      proxyPass = "https://github-pages";
      # GitHub Pages picks the site by the Host header and the TLS server
      # name, so send its own name for both
      recommendedProxySettings = false;
      extraConfig = ''
        proxy_set_header Host ${origin};
        proxy_ssl_server_name on;
        proxy_ssl_name ${origin};
        proxy_ssl_verify on;
        # The certificate has two intermediates; nginx checks one by default
        proxy_ssl_verify_depth 3;
        proxy_ssl_trusted_certificate /etc/ssl/certs/ca-certificates.crt;
        # Keep a folder's added slash on this host
        proxy_redirect https://${origin}/ /;
        proxy_redirect http://${origin}/ /;
      '';
    };
  };
}
