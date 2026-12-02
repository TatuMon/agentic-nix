{ ... }:
{
  config = {
    programs.opencode.settings.permissions = import ../../permissions;
  };
}
