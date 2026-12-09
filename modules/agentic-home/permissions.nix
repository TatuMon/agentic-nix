{ ... }:
{
  config = {
    programs.opencode.settings.permissions = import ../../common/permissions;
  };
}
