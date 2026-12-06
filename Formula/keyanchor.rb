class Keyanchor < Formula
  desc "Bind your SSH identity key to a post-quantum key, anchored in Bitcoin"
  homepage "https://github.com/JustaRsearchGuy/keyanchor"
  url "https://github.com/JustaRsearchGuy/keyanchor/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "1b02e7461aec9cb62f1401119cd5bb2cf17c6f7908683be1ed25c28d1640b681"
  license "Apache-2.0"

  depends_on "python@3.13"

  def install
    libexec.install "keyanchor"
    (bin/"keyanchor").write <<~SH
      #!/bin/bash
      export PYTHONPATH="#{libexec}${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{Formula["python@3.13"].opt_bin}/python3.13" -m keyanchor "$@"
    SH
    chmod 0755, bin/"keyanchor"  # Pathname#write creates 0644; completions below run it
    bin.install_symlink bin/"keyanchor" => "ka"  # short name, same program
    # Tab completion for both names (bash loads per command name; fish too).
    (bash_completion/"keyanchor").write Utils.safe_popen_read(bin/"keyanchor", "completions", "bash")
    bash_completion.install_symlink bash_completion/"keyanchor" => "ka"
    fish = Utils.safe_popen_read(bin/"keyanchor", "completions", "fish")
    (fish_completion/"keyanchor.fish").write fish
    (fish_completion/"ka.fish").write fish
    (zsh_completion/"_keyanchor").write Utils.safe_popen_read(bin/"keyanchor", "completions", "zsh")  # covers ka
  end

  def caveats
    <<~EOS
      keyanchor needs OpenSSH 10.6 or newer for post-quantum keys. Install it next to the system one:
        brew install openssh && brew unlink openssh
      Then just run: keyanchor   (or the short name: ka)
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/keyanchor --version")
    assert_match "guided setup", shell_output("#{bin}/keyanchor --help")
    assert_match version.to_s, shell_output("#{bin}/ka --version")
  end
end
