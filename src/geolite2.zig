const collection = @import("collection.zig");

/// Country represents a record in the GeoLite2-Country database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoLite2-Country-Test.json.
/// It can be used for geolocation at the country-level for analytics, content customization,
/// or compliance use cases in territories that are not disputed.
pub const Country = struct {
    continent: Self.Continent = .{},
    country: Self.Country = .{},
    registered_country: Self.Country = .{},
    represented_country: Self.RepresentedCountry = .{},

    const Self = @This();
    pub const Continent = struct {
        code: ?[]const u8 = null,
        geoname_id: ?u32 = null,
        names: ?collection.Map([]const u8) = null,
    };
    pub const Country = struct {
        geoname_id: ?u32 = null,
        is_in_european_union: bool = false,
        iso_code: ?[]const u8 = null,
        names: ?collection.Map([]const u8) = null,
    };
    pub const RepresentedCountry = struct {
        geoname_id: ?u32 = null,
        is_in_european_union: bool = false,
        iso_code: ?[]const u8 = null,
        names: ?collection.Map([]const u8) = null,
        type: ?[]const u8 = null,
    };
};

/// City represents a record in the GeoLite2-City database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoLite2-City-Test.json.
/// It can be used for geolocation down to the city or postal code for analytics and content customization.
pub const City = struct {
    city: Self.City = .{},
    continent: Country.Continent = .{},
    country: Country.Country = .{},
    location: Self.Location = .{},
    postal: Self.Postal = .{},
    registered_country: Country.Country = .{},
    represented_country: Country.RepresentedCountry = .{},
    subdivisions: ?collection.Array(Self.Subdivision) = null,

    const Self = @This();
    pub const City = struct {
        geoname_id: ?u32 = null,
        names: ?collection.Map([]const u8) = null,
    };
    pub const Location = struct {
        accuracy_radius: ?u16 = null,
        latitude: ?f64 = null,
        longitude: ?f64 = null,
        time_zone: ?[]const u8 = null,
    };
    pub const Postal = struct {
        code: ?[]const u8 = null,
    };
    pub const Subdivision = struct {
        geoname_id: ?u32 = null,
        iso_code: ?[]const u8 = null,
        names: ?collection.Map([]const u8) = null,
    };
};

/// Provides the autonomous system number and organization for IP addresses for analytics,
/// e.g., https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoLite2-ASN-Test.json.
pub const ASN = struct {
    autonomous_system_number: ?u32 = null,
    autonomous_system_organization: ?[]const u8 = null,
};
