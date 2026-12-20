{
  # thinceller/personal-agent の CI 用 self-hosted runner。user / group を書かないと
  # nix-darwin が専用ユーザー _github-runner を作り、launchd daemon として起動する。
  # 登録トークンは 1 時間で失効する使い捨てなので sops で管理せず、tokenFile に手で置く
  # (所有者 _github-runner、権限 600)。手順は docs/reference/github-runners.md。
  services.github-runners.personal-agent = {
    enable = true;
    url = "https://github.com/thinceller/personal-agent";
    tokenFile = "/var/lib/github-runners/personal-agent.token";
    extraLabels = [ "personal-agent" ];
  };
}
