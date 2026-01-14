{ config, lib, pkgs, ... }:

let
  cfg = config.services.minecraft-web-client;
in
{
  options.services.minecraft-web-client = {
    enable = lib.mkEnableOption "minecraft-web-client service";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.minecraft-web-client;
      defaultText = "pkgs.minecraft-web-client";
      description = "The minecraft-web-client package to use";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 25580;
      description = "Port for the web client server";
    };

    minecraftHost = lib.mkOption {
      type = lib.types.str;
      default = "localhost";
      description = "Minecraft server host to connect to";
    };

    minecraftPort = lib.mkOption {
      type = lib.types.port;
      default = 25565;
      description = "Minecraft server port";
    };

    user = lib.mkOption {
      type = lib.types.str;
      default = "minecraft-web";
      description = "User to run the service as";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "minecraft-web";
      description = "Group to run the service as";
    };

    dataDir = lib.mkOption {
      type = lib.types.path;
      default = "/var/lib/minecraft-web-client";
      description = "Directory for service data";
    };
  };

  config = lib.mkIf cfg.enable {
    # Create user and group
    users.users.${cfg.user} = {
      group = cfg.group;
      system = true;
      home = cfg.dataDir;
      createHome = true;
    };

    users.groups.${cfg.group} = {};

    # Ensure data directory exists with correct permissions
    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0755 ${cfg.user} ${cfg.group} - -"
    ];

    # Generate config.json with specified settings
    environment.etc."minecraft-web-client/config.json".source = pkgs.writeTextFile {
      name = "config.json";
      text = ''
        {
          "version": 1,
          "defaultHost": "${cfg.minecraftHost}:${toString cfg.minecraftPort}",
          "defaultProxy": "",
          "mapsProvider": "https://maps.mcraft.fun/",
          "skinTexturesProxy": "",
          "peerJsServer": "",
          "peerJsServerFallback": "https://p2p.mcraft.fun",
          "promoteServers": [],
          "rightSideText": "Minecraft Web Client",
          "splashText": "Connected to local server!",
          "splashTextFallback": "Welcome!",
          "pauseLinks": [
            [
              {"type": "github"},
              {"type": "discord"}
            ]
          ],
          "defaultUsername": "Player{0-9999}",
          "mobileButtons": []
        }
      '';
    };

    # Firewall - allow port
    networking.firewall.allowedTCPPorts = [ cfg.port ];

    # Systemd service
    systemd.services.minecraft-web-client = {
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      description = "Minecraft Web Client Service";
      documentation = "https://github.com/zardoy/minecraft-web-client";

      serviceConfig = {
        Type = "simple";
        Restart = "always";
        RestartSec = 10;
        User = cfg.user;
        Group = cfg.group;
        WorkingDirectory = "${cfg.package}/share/minecraft-web-client";
        ExecStart = "${cfg.package}/bin/minecraft-web-client --port ${toString cfg.port}";

        # Security hardening
        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        ReadWritePaths = cfg.dataDir;

        # Environment
        Environment = [
          "NODE_ENV=production"
        ];

        # Logging
        StandardOutput = "journal";
        StandardError = "journal";
        SyslogIdentifier = "minecraft-web-client";
      };
    };
  };
}
