#!/usr/bin/env ruby
# frozen_string_literal: true

# Pick a wifi network and connect to it through NetworkManager.
#
#   wifi.rb                  scan, then choose from a list (fzf)
#   wifi.rb <name>           connect to a named network
#   wifi.rb --hidden <name>  connect to a network that does not broadcast
#
# nmcli asks for the password itself (--ask), so it never lands in the shell
# history or the process list.

Network = Struct.new(:active, :signal, :security, :ssid)

def scan
  output = IO.popen(
    %w[nmcli --terse --fields IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan yes],
    &:read
  )
  abort "Could not scan. Is NetworkManager running, and wifi on (nmcli radio wifi on)?" unless $?.success?

  networks = output.each_line(chomp: true).map do |line|
    # Terse mode separates fields with ":" and backslash-escapes literal ones.
    active, signal, security, ssid = line.split(/(?<!\\):/, 4).map { _1.to_s.gsub(/\\(.)/, '\1') }
    Network.new(active == "*", signal.to_i, security, ssid.to_s)
  end

  # One row per name: the connected access point if any, else the strongest.
  networks.reject { _1.ssid.empty? }
          .sort_by { [_1.active ? 0 : 1, -_1.signal] }
          .uniq(&:ssid)
end

def pick(networks)
  abort "No networks found." if networks.empty?

  rows = networks.each_with_index.map do |network, index|
    # Network names are chosen by strangers: keep control characters off screen.
    name = network.ssid.scrub("?").gsub(/[[:cntrl:]]/, "?")
    security = network.security.empty? ? "open" : network.security
    format("%d\t%s %3d%%  %-10s  %s", index, network.active ? "*" : " ", network.signal, security, name)
  end

  choice = IO.popen(["fzf", "--delimiter=\t", "--with-nth=2..", "--prompt=wifi> ", "--height=~60%"], "r+") do |fzf|
    fzf.puts(rows)
    fzf.close_write
    fzf.read
  end
  exit 0 if choice.empty? # cancelled

  networks.fetch(choice.to_i).ssid
end

hidden = !ARGV.delete("--hidden").nil?
ssid = ARGV.first
abort "Usage: wifi.rb --hidden <name>" if hidden && !ssid
ssid ||= pick(scan)

command = ["nmcli", "--ask", "device", "wifi", "connect", ssid]
command.push("hidden", "yes") if hidden

unless system(*command)
  warn "\nConnection failed. If a saved password is wrong, forget the network and retry:"
  warn "  nmcli connection delete id <name>"
  exit 1
end
