const std = @import("std");

// Represents an IP network.
pub const Network = struct {
    ip: std.Io.net.IpAddress,
    prefix_len: usize = 0,

    pub const all_ipv4 = Network{
        .ip = std.Io.net.IpAddress.parse("0.0.0.0", 0) catch unreachable,
    };
    pub const all_ipv6 = Network{
        .ip = std.Io.net.IpAddress.parse("::", 0) catch unreachable,
    };

    pub const ParseError = error{
        InvalidAddress,
        InvalidPrefixLen,
    };

    // Parses an IP address or CIDR string like "1.0.0.0/24".
    pub fn parse(s: []const u8) ParseError!Network {
        if (std.mem.findScalar(u8, s, '/')) |sep| {
            const ip = std.Io.net.IpAddress.parse(s[0..sep], 0) catch {
                return error.InvalidAddress;
            };

            const prefix = s[sep + 1 ..];
            if (prefix.len == 0 or std.mem.findNone(u8, prefix, "0123456789") != null) {
                return error.InvalidPrefixLen;
            }
            const prefix_len = std.fmt.parseInt(usize, prefix, 10) catch {
                return error.InvalidPrefixLen;
            };
            const max_prefix_len: usize = switch (ip) {
                .ip4 => 32,
                .ip6 => 128,
            };
            if (prefix_len > max_prefix_len) {
                return error.InvalidPrefixLen;
            }

            return .{
                .ip = ip,
                .prefix_len = prefix_len,
            };
        }

        const ip = std.Io.net.IpAddress.parse(s, 0) catch {
            return error.InvalidAddress;
        };
        return .{
            .ip = ip,
            .prefix_len = switch (ip) {
                .ip4 => 32,
                .ip6 => 128,
            },
        };
    }

    pub fn format(self: Network, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        // An IPv6 address (39), "/", and a prefix length of up to 3 digits.
        var buf: [39 + 1 + 3]u8 = undefined;
        var n = switch (self.ip) {
            .ip4 => |v| appendIp4(&buf, v.bytes),
            .ip6 => |v| appendIp6(&buf, v.bytes),
        };

        const prefix_len = std.math.cast(u8, self.prefix_len) orelse {
            try writer.writeAll(buf[0..n]);
            return writer.print("/{}", .{self.prefix_len});
        };

        buf[n] = '/';
        n += 1 + appendDec(buf[n + 1 ..], prefix_len);

        try writer.writeAll(buf[0..n]);
    }
};

// Writes an IPv4 address in dotted decimal and returns the length.
fn appendIp4(buf: []u8, b: [4]u8) usize {
    var n: usize = 0;
    for (b, 0..) |x, i| {
        if (i > 0) {
            buf[n] = '.';
            n += 1;
        }

        n += appendDec(buf[n..], x);
    }

    return n;
}

// Writes an IPv6 address in the RFC 5952 form:
// lowercase hex without leading zeros, the first longest run of two or more zero groups as "::",
// and an IPv4-mapped address as ::ffff:a.b.c.d.
// An IPv4-compatible address ::a.b.c.d stays hex.
// Returns the length.
fn appendIp6(buf: []u8, b: [16]u8) usize {
    if (std.Io.net.Ip4Address.fromIp6(.{ .bytes = b, .port = 0 })) |ip4| {
        buf[0..7].* = "::ffff:".*;
        return 7 + appendIp4(buf[7..], ip4.bytes);
    }

    var groups: [8]u16 = undefined;
    for (0..8) |i| {
        groups[i] = std.mem.readInt(u16, b[2 * i ..][0..2], .big);
    }

    // The first longest run of zero groups.
    var zeros_start: usize = 0;
    var zeros_len: usize = 0;
    var run_len: usize = 0;
    for (groups, 0..) |g, i| {
        run_len = if (g == 0) run_len + 1 else 0;
        if (run_len > zeros_len) {
            zeros_len = run_len;
            zeros_start = i + 1 - run_len;
        }
    }

    // A run of one zero group is not shortened.
    var n: usize = 0;
    var i: usize = 0;
    while (i < groups.len) : (i += 1) {
        if (zeros_len > 1 and i == zeros_start) {
            buf[n..][0..2].* = "::".*;
            n += 2;
            i += zeros_len;

            if (i == groups.len) {
                break;
            }
        } else if (i > 0) {
            buf[n] = ':';
            n += 1;
        }

        n += appendHex(buf[n..], groups[i]);
    }

    return n;
}

// Writes x in lowercase hex without leading zeros and returns the length.
fn appendHex(buf: []u8, x: u16) usize {
    const digits = "0123456789abcdef";
    var n: usize = 0;
    if (x >= 0x1000) {
        buf[n] = digits[x >> 12];
        n += 1;
    }
    if (x >= 0x100) {
        buf[n] = digits[x >> 8 & 0xf];
        n += 1;
    }
    if (x >= 0x10) {
        buf[n] = digits[x >> 4 & 0xf];
        n += 1;
    }

    buf[n] = digits[x & 0xf];

    return n + 1;
}

// Writes x in decimal and returns the length.
fn appendDec(buf: []u8, x: u8) usize {
    if (x >= 100) {
        buf[0] = '0' + x / 100;
        buf[1..3].* = std.fmt.digits2(x % 100);
        return 3;
    }
    if (x >= 10) {
        buf[0..2].* = std.fmt.digits2(x);
        return 2;
    }

    buf[0] = '0' + x;

    return 1;
}

test "Network.format" {
    const tests = [_]struct {
        addr: []const u8,
        prefix_len: usize,
        want: []const u8,
    }{
        .{
            .addr = "89.160.20.128",
            .prefix_len = 64,
            .want = "89.160.20.128/64",
        },
        .{
            .addr = "1000:0ac3:22a2:0000:0000:4b3c:0504:1234",
            .prefix_len = 64,
            .want = "1000:ac3:22a2::4b3c:504:1234/64",
        },
        .{
            .addr = "::",
            .prefix_len = 64,
            .want = "::/64",
        },
        .{
            .addr = "2001:db8::",
            .prefix_len = 64,
            .want = "2001:db8::/64",
        },
        .{
            .addr = "::1",
            .prefix_len = 64,
            .want = "::1/64",
        },
        .{
            .addr = "2001:db8:0:1:1:1:1:1",
            .prefix_len = 64,
            .want = "2001:db8:0:1:1:1:1:1/64",
        },
        .{
            .addr = "2001:0:0:1:0:0:1:1",
            .prefix_len = 64,
            .want = "2001::1:0:0:1:1/64",
        },
        .{
            .addr = "2001:0:0:1:0:0:0:1",
            .prefix_len = 64,
            .want = "2001:0:0:1::1/64",
        },
        .{
            .addr = "::ffff:1.2.3.4",
            .prefix_len = 64,
            .want = "::ffff:1.2.3.4/64",
        },
        .{
            .addr = "0.9.10.99",
            .prefix_len = 9,
            .want = "0.9.10.99/9",
        },
        .{
            .addr = "100.199.200.255",
            .prefix_len = 10,
            .want = "100.199.200.255/10",
        },
        .{
            .addr = "f:10:ff:100:fff:1000:ffff:1",
            .prefix_len = 99,
            .want = "f:10:ff:100:fff:1000:ffff:1/99",
        },
        .{
            .addr = "::ffff:100.9.10.255",
            .prefix_len = 100,
            .want = "::ffff:100.9.10.255/100",
        },
        .{
            .addr = "ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff",
            .prefix_len = 128,
            .want = "ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff/128",
        },
        .{
            .addr = "1.2.3.4",
            .prefix_len = 255,
            .want = "1.2.3.4/255",
        },
        .{
            .addr = "1.2.3.4",
            .prefix_len = 256,
            .want = "1.2.3.4/256",
        },
        .{
            .addr = "1.2.3.4",
            .prefix_len = 1000,
            .want = "1.2.3.4/1000",
        },
        .{
            .addr = "::1",
            .prefix_len = 99999,
            .want = "::1/99999",
        },
    };

    var buf: [128]u8 = undefined;
    for (tests) |tc| {
        const addr = Network{
            .ip = try std.Io.net.IpAddress.parse(tc.addr, 0),
            .prefix_len = tc.prefix_len,
        };
        const got = try std.mem.print(&buf, "{f}", .{addr});
        try std.testing.expectEqualStrings(tc.want, got);
    }
}

test "Network.parse" {
    var buf: [128]u8 = undefined;

    const v4 = try Network.parse("1.0.0.0/24");
    const got_v4 = try std.mem.print(&buf, "{f}", .{v4});
    try std.testing.expectEqualStrings("1.0.0.0/24", got_v4);

    const v6 = try Network.parse("2001:db8::/32");
    const got_v6 = try std.mem.print(&buf, "{f}", .{v6});
    try std.testing.expectEqualStrings("2001:db8::/32", got_v6);

    const no_cidr_v4 = try Network.parse("10.0.0.1");
    try std.testing.expectEqual(32, no_cidr_v4.prefix_len);

    const no_cidr_v6 = try Network.parse("2001:db8::1");
    try std.testing.expectEqual(128, no_cidr_v6.prefix_len);

    // A prefix wider than the address is rejected.
    try std.testing.expectError(error.InvalidPrefixLen, Network.parse("1.2.3.4/33"));
    try std.testing.expectError(error.InvalidPrefixLen, Network.parse("2001:db8::/129"));
    try std.testing.expectError(error.InvalidPrefixLen, Network.parse("1.2.3.4/x"));
    try std.testing.expectError(error.InvalidPrefixLen, Network.parse("1.2.3.4/+24"));
    try std.testing.expectError(error.InvalidPrefixLen, Network.parse("1.2.3.4/2_4"));
    try std.testing.expectError(error.InvalidPrefixLen, Network.parse("1.2.3.4/-0"));
    try std.testing.expectError(error.InvalidPrefixLen, Network.parse("1.2.3.4/"));
    try std.testing.expectError(error.InvalidPrefixLen, Network.parse("1.2.3.4/ 24"));
    try std.testing.expectError(error.InvalidAddress, Network.parse("nope/8"));
    try std.testing.expectError(error.InvalidAddress, Network.parse("1.2.3"));

    // The exact boundary is accepted.
    var got = try Network.parse("1.2.3.4/32");
    try std.testing.expectEqual(32, got.prefix_len);

    got = try Network.parse("2001:db8::/128");
    try std.testing.expectEqual(128, got.prefix_len);

    got = try Network.parse("1.2.3.0/024");
    try std.testing.expectEqual(24, got.prefix_len);
}

// Represents IPv4 or IPv6 bytes.
pub const IP = union(enum) {
    v4: [4]u8,
    v6: [16]u8,

    pub fn from(addr: std.Io.net.IpAddress) IP {
        return switch (addr) {
            .ip4 => |v| .{ .v4 = v.bytes },
            .ip6 => |v| .{ .v6 = v.bytes },
        };
    }

    pub fn bitAt(self: IP, index: usize) usize {
        return switch (self) {
            .v4 => |b| 1 & std.math.shr(usize, b[index >> 3], 7 - (index % 8)),
            .v6 => |b| 1 & std.math.shr(usize, b[index >> 3], 7 - (index % 8)),
        };
    }

    pub fn bitCount(self: IP) usize {
        return switch (self) {
            .v4 => 32,
            .v6 => 128,
        };
    }

    pub fn isV4InV6(self: IP) bool {
        return switch (self) {
            .v4 => false,
            .v6 => |b| std.mem.allEqual(u8, b[0..12], 0),
        };
    }

    /// Zeros out bits after prefix_len.
    pub fn mask(self: IP, prefix_len: usize) IP {
        return switch (self) {
            .v4 => |b| {
                // Combines IP bytes into a big-endian u32, e.g.,
                // 89.160.20.128 = 89 << 24 | 160 << 16 | 20 << 8 | 128
                const ip_as_number = std.mem.readInt(u32, &b, .big);
                const bitmask = std.math.shl(u32, std.math.maxInt(u32), 32 - prefix_len);

                var out: [4]u8 = undefined;
                std.mem.writeInt(u32, &out, ip_as_number & bitmask, .big);

                return .{ .v4 = out };
            },
            .v6 => |b| {
                const ip_as_number = std.mem.readInt(u128, &b, .big);
                const bitmask = std.math.shl(u128, std.math.maxInt(u128), 128 - prefix_len);

                var out: [16]u8 = undefined;
                std.mem.writeInt(u128, &out, ip_as_number & bitmask, .big);

                return .{ .v6 = out };
            },
        };
    }

    // The network of this address, in the address's own family.
    pub fn network(self: IP, prefix_len: usize) Network {
        return switch (self) {
            .v4 => |b| .{
                .ip = .{ .ip4 = .{ .bytes = b, .port = 0 } },
                .prefix_len = prefix_len,
            },
            .v6 => |b| .{
                .ip = .{ .ip6 = .{ .bytes = b, .port = 0 } },
                .prefix_len = prefix_len,
            },
        };
    }

    // Like network, but reports a network inside ::/96 as IPv4,
    // the way a scan reports the IPv4 subtree of an IPv6 tree.
    pub fn scanNetwork(self: IP, prefix_len: usize) Network {
        return switch (self) {
            .v4 => self.network(prefix_len),
            .v6 => |b| if (std.mem.allEqual(u8, b[0..12], 0) and prefix_len >= 96) .{
                .ip = .{ .ip4 = .{ .bytes = b[12..16].*, .port = 0 } },
                .prefix_len = prefix_len - 96,
            } else .{
                .ip = .{ .ip6 = .{ .bytes = b, .port = 0 } },
                .prefix_len = prefix_len,
            },
        };
    }
};

test "IP.scanNetwork reports a network inside ::/96 as IPv4" {
    const tests = [_]struct {
        addr: []const u8,
        prefix_len: usize,
        want: []const u8,
    }{
        .{
            .addr = "::",
            .prefix_len = 95,
            .want = "::/95",
        },
        .{
            .addr = "::",
            .prefix_len = 96,
            .want = "0.0.0.0/0",
        },
        .{
            .addr = "::1.2.3.0",
            .prefix_len = 120,
            .want = "1.2.3.0/24",
        },
        .{
            .addr = "::1:1.2.3.0",
            .prefix_len = 120,
            .want = "::1:102:300/120",
        },
        .{
            .addr = "1.2.3.0",
            .prefix_len = 24,
            .want = "1.2.3.0/24",
        },
    };

    var buf: [64]u8 = undefined;
    for (tests) |tc| {
        const ip = IP.from(try std.Io.net.IpAddress.parse(tc.addr, 0));
        const got = try std.mem.print(&buf, "{f}", .{ip.scanNetwork(tc.prefix_len)});
        try std.testing.expectEqualStrings(tc.want, got);
    }
}

test "IP.mask" {
    const tests = [_]struct {
        addr: []const u8,
        prefix_len: usize,
        want: []const u8,
    }{
        // IPv4 partial byte boundary.
        .{
            .addr = "89.160.20.128",
            .prefix_len = 17,
            .want = "89.160.0.0/17",
        },
        // IPv4 byte boundaries.
        .{
            .addr = "89.160.20.128",
            .prefix_len = 8,
            .want = "89.0.0.0/8",
        },
        .{
            .addr = "89.160.20.128",
            .prefix_len = 24,
            .want = "89.160.20.0/24",
        },
        // IPv4 zero prefix (all bits masked).
        .{
            .addr = "89.160.20.128",
            .prefix_len = 0,
            .want = "0.0.0.0/0",
        },
        // IPv4 full prefix (no bits masked).
        .{
            .addr = "89.160.20.128",
            .prefix_len = 32,
            .want = "89.160.20.128/32",
        },
        // IPv6 byte boundary.
        .{
            .addr = "2001:218:ffff:ffff:ffff:ffff:ffff:ffff",
            .prefix_len = 32,
            .want = "2001:218::/32",
        },
        // IPv6 partial byte boundary: /28 keeps top 4 bits of byte 3.
        .{
            .addr = "2a02:ffff::",
            .prefix_len = 28,
            .want = "2a02:fff0::/28",
        },
        // IPv6 zero prefix.
        .{
            .addr = "2001:218:ffff:ffff:ffff:ffff:ffff:ffff",
            .prefix_len = 0,
            .want = "::/0",
        },
        // IPv6 full prefix (no bits masked).
        .{
            .addr = "2001:218:ffff:ffff:ffff:ffff:ffff:ffff",
            .prefix_len = 128,
            .want = "2001:218:ffff:ffff:ffff:ffff:ffff:ffff/128",
        },
    };

    var buf: [64]u8 = undefined;
    for (tests) |tc| {
        const ip = IP.from(try std.Io.net.IpAddress.parse(tc.addr, 0));
        const masked = ip.mask(tc.prefix_len).network(tc.prefix_len);
        const got = try std.mem.print(&buf, "{f}", .{masked});

        try std.testing.expectEqualStrings(tc.want, got);
    }
}
