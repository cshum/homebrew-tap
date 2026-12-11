class LunarHdmiWakeFix < Formula
  desc "Fix Lunar DDC brightness/volume after wake on Apple Silicon HDMI"
  homepage "https://github.com/cshum/lunar-hdmi-wake-fix"
  url "https://github.com/cshum/lunar-hdmi-wake-fix/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "94004137cddc73b894ed83efad676114ca36c1948fd54dfebbf69420c82bd993"
  license "MIT"

  depends_on :macos
  depends_on "sleepwatcher"

  def install
    libexec.install "bin/lunar-ddc-wake-guard.sh", "bin/lunar-ddc-watch.sh"
    inreplace "bin/lunar-hdmi-wake-fix",
              'LIBEXEC_DIR=""',
              "LIBEXEC_DIR=\"#{opt_libexec}\""
    bin.install "bin/lunar-hdmi-wake-fix"
  end

  service do
    run ["/bin/bash", opt_libexec/"lunar-ddc-watch.sh"]
    keep_alive true
    process_type :background
    log_path var/"log/lunar-ddc-watch.log"
    error_log_path var/"log/lunar-ddc-watch.log"
  end

  def caveats
    <<~EOS
      Run the one-time setup to apply HDMI-safe Lunar prefs, wire ~/.wakeup,
      and start the display-wake & sleepwatcher services:

        lunar-hdmi-wake-fix setup

      Check live DDC health and service status anytime:

        lunar-hdmi-wake-fix status
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lunar-hdmi-wake-fix --version")
  end
end
