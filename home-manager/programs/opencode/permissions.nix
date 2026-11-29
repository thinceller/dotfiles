# default.nix / server.nix 共通の opencode 権限ルール。
# 最後にマッチしたルールが勝つ。既定は全 action が allow なので、許可ルールは書かない
# (read/edit の "*" allow を足すと、plan / explore エージェントの編集禁止を上書きしてしまう)。
[
  {
    action = "shell";
    resource = "*";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "ls*";
    effect = "allow";
  }
  {
    action = "shell";
    resource = "grep*";
    effect = "allow";
  }
  {
    action = "shell";
    resource = "git status*";
    effect = "allow";
  }
  {
    action = "shell";
    resource = "git diff*";
    effect = "allow";
  }
  {
    action = "shell";
    resource = "git log*";
    effect = "allow";
  }
  {
    action = "shell";
    resource = "rm*";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "git merge*";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "git rebase*";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "git push*";
    effect = "ask";
  }
  {
    action = "shell";
    resource = "sudo*";
    effect = "deny";
  }
  {
    action = "read";
    resource = "*.env";
    effect = "deny";
  }
  {
    action = "read";
    resource = "*.env.*";
    effect = "deny";
  }
  {
    action = "read";
    resource = "~/.ssh/**";
    effect = "deny";
  }
  {
    action = "edit";
    resource = "*.env*";
    effect = "deny";
  }
  {
    action = "edit";
    resource = "~/.ssh/**";
    effect = "deny";
  }
  {
    action = "external_directory";
    resource = "*";
    effect = "ask";
  }
]
