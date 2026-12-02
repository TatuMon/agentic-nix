[
  {
    action = "shell";
    resource = "*";
    effect = "allow";
  }
  {
    action = "shell";
    resource = "git commit *";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "git push";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "git push *";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "git push --force *";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "git rebase *";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "git reset --hard *";
    effect = "ask";
  }
  {
    action = "read";
    resource = "*";
    effect = "allow";
  }
  {
    action = "read";
    resource = "**/.env";
    effect = "ask";
  }
  {
    action = "read";
    resource = "**/.env.*";
    effect = "ask";
  }
  {
    action = "read";
    resource = "**/credentials.json";
    effect = "deny";
  }
  {
    action = "read";
    resource = "**/secrets/**";
    effect = "ask";
  }
  {
    action = "read";
    resource = "*.env";
    effect = "ask";
  }
  {
    action = "read";
    resource = "*.env.*";
    effect = "ask";
  }
]
