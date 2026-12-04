{ pkgs, ... }:
{
  imports = [ ./session.nix ];

  # Enable the COSMIC login manager
  services.displayManager.cosmic-greeter.enable = true;

  # greetd starts the greeter session with the hardcoded "greetd-greeter"
  # PAM service, which NixOS does not define. Without it the stack is
  # empty, pam_setcred returns PAM_IGNORE, and greetd aborts with
  # "unable to start greeter: ... pam_setcred: IGNORE", leaving boot
  # stuck at "Reached target Graphical Interface".
  # The session stack must include pam_systemd: it registers a logind
  # session for the greeter user and exports XDG_RUNTIME_DIR, which
  # cosmic-comp needs to create its Wayland socket. Without it the
  # greeter child gets no WAYLAND_DISPLAY, winit falls back to X11 and
  # cosmic-greeter panics with XOpenDisplayFailed.
  security.pam.services.greetd-greeter.text = ''
    auth     required pam_permit.so
    account  required pam_permit.so
    password required pam_permit.so
    session  required pam_loginuid.so
    session  optional ${pkgs.systemd}/lib/security/pam_systemd.so
    session  required pam_permit.so
  '';

  # Enable the COSMIC desktop environment
  services.desktopManager.cosmic.enable = true;

  # Drop COSMIC apps
  environment.cosmic.excludePackages = with pkgs; [
    cosmic-store
    cosmic-term
    cosmic-screenshot
    cosmic-player
  ];

  environment.systemPackages = with pkgs; [
    brightnessctl
    kdePackages.gwenview
    pwvucontrol
  ];

  # Enable global clipboard
  environment.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = "1";

  # Backlight control for niri
  services.udev.packages = with pkgs; [
    brightnessctl
  ];
  services.system76-scheduler.enable = true;
  hardware.system76.power-daemon.enable = true;
}
