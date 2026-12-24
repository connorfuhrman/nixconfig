{ ... }: {
  # Low-privilege headless account on mac-mini for AI agents over Tailscale SSH.
  flake.modules.darwin.clanker =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      agentUser = "clanker";
      agentHome = "/Users/${agentUser}";
      workspace = "${agentHome}/workspace";
      postActivationBody =
        builtins.replaceStrings
          [
            "@clankerHome@"
            "@clankerUser@"
            "@workspace@"
          ]
          [
            agentHome
            agentUser
            workspace
          ]
          (builtins.readFile ./clanker/post-activation.sh);
    in
    {
      programs.bash.enable = true;

      users.knownUsers = lib.mkAfter [ agentUser ];
      users.users.${agentUser} = {
        uid = lib.mkDefault 537;
        gid = lib.mkDefault 20;
        home = agentHome;
        description = "AI agent batch jobs (Tailscale SSH)";
        isHidden = true;
        createHome = true;
        shell = pkgs.bashInteractive;
        packages = with pkgs; [
          bash
          coreutils
          curl
          git
          jq
          ripgrep
        ];
      };

      # Pinned nix-darwin has no services.openssh.allowUsers; Remote Login user
      # allowlisting is handled in post-activation (com.apple.access_ssh).
      services.openssh.extraConfig = ''
        Match User ${agentUser}
          PasswordAuthentication no
          KbdInteractiveAuthentication no
          AllowAgentForwarding no
          AllowTcpForwarding no
          AllowStreamLocalForwarding no
          X11Forwarding no
          PermitTunnel no
          GatewayPorts no
      '';

      system.activationScripts.postActivation.text = lib.mkAfter postActivationBody;
    };
}
