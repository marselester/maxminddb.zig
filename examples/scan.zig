const std = @import("std");
const maxminddb = @import("maxminddb");

const db_path = "test-data/test-data/GeoLite2-City-Test.mmdb";

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const io = init.io;

    var db = try maxminddb.Reader.mmap(allocator, io, db_path, .{});
    defer db.close();

    var it = try db.scan(maxminddb.geolite2.City, allocator, null, .{});

    var n: usize = 0;
    while (try it.next()) |item| {
        defer item.deinit();

        const continent = item.value.continent.code orelse "";
        const country = item.value.country.iso_code orelse "";
        var city: []const u8 = "";
        if (item.value.city.names) |city_names| {
            city = city_names.get("en") orelse "";
        }

        if (city.len != 0) {
            std.debug.print("{f} {s}-{s}-{s}\n", .{
                item.network,
                continent,
                country,
                city,
            });
        } else if (country.len != 0) {
            std.debug.print("{f} {s}-{s}\n", .{
                item.network,
                continent,
                country,
            });
        } else if (continent.len != 0) {
            std.debug.print("{f} {s}\n", .{
                item.network,
                continent,
            });
        }

        n += 1;
    }

    std.debug.print("processed {d} items\n", .{n});
}
