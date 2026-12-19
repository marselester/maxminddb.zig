const collection = @import("collection.zig");

/// Country represents a record in the GeoIP2-Country database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-Country-Test.json.
///
/// It can be used for geolocation at the country-level for analytics, content customization,
/// or compliance use cases in territories that are not disputed.
pub const Country = struct {
    continent: Self.Continent = .{},
    country: Self.Country = .{},
    registered_country: Self.Country = .{},
    represented_country: Self.RepresentedCountry = .{},
    traits: Self.Traits = .{},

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
    pub const Traits = struct {
        is_anycast: bool = false,
    };
};

/// City represents a record in the GeoIP2-City database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-City-Test.json.
///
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
    traits: Country.Traits = .{},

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

/// Enterprise represents a record in the GeoIP2-Enterprise database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-Enterprise-Test.json.
/// Determine geolocation data such as country, region, state, city, ZIP/postal code,
/// and additional intelligence such as confidence factors, ISP, domain, and connection type.
pub const Enterprise = struct {
    city: Self.City = .{},
    continent: Self.Continent = .{},
    country: Self.Country = .{},
    location: Self.Location = .{},
    postal: Self.Postal = .{},
    registered_country: Self.RegisteredCountry = .{},
    represented_country: Self.RepresentedCountry = .{},
    subdivisions: ?collection.Array(Self.Subdivision) = null,
    traits: Self.Traits = .{},

    const Self = @This();
    pub const City = struct {
        confidence: ?u16 = null,
        geoname_id: ?u32 = null,
        names: ?collection.Map([]const u8) = null,
    };
    pub const Continent = struct {
        code: ?[]const u8 = null,
        geoname_id: ?u32 = null,
        names: ?collection.Map([]const u8) = null,
    };
    pub const Country = struct {
        confidence: ?u16 = null,
        geoname_id: ?u32 = null,
        is_in_european_union: bool = false,
        iso_code: ?[]const u8 = null,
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
        confidence: ?u16 = null,
    };
    pub const RegisteredCountry = struct {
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
    pub const Subdivision = struct {
        confidence: ?u16 = null,
        geoname_id: ?u32 = null,
        iso_code: ?[]const u8 = null,
        names: ?collection.Map([]const u8) = null,
    };
    pub const Traits = struct {
        autonomous_system_number: ?u32 = null,
        autonomous_system_organization: ?[]const u8 = null,
        connection_type: ?[]const u8 = null,
        domain: ?[]const u8 = null,
        is_anycast: bool = false,
        isp: ?[]const u8 = null,
        mobile_country_code: ?[]const u8 = null,
        mobile_network_code: ?[]const u8 = null,
        organization: ?[]const u8 = null,
        user_type: ?[]const u8 = null,
    };
};

/// ISP represents a record in the GeoIP2-ISP database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-ISP-Test.json.
/// Determine the Internet Service Provider, organization name, and autonomous system organization
/// and number associated with an IP address.
pub const ISP = struct {
    autonomous_system_number: ?u32 = null,
    autonomous_system_organization: ?[]const u8 = null,
    isp: ?[]const u8 = null,
    mobile_country_code: ?[]const u8 = null,
    mobile_network_code: ?[]const u8 = null,
    organization: ?[]const u8 = null,
};

/// ConnectionType represents a record in the GeoIP2-Connection-Type database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-Connection-Type-Test.json.
/// Determine the connection type of your visitors based on their IP address.
/// The database identifies cellular, cable/DSL, and corporate connection speeds.
pub const ConnectionType = struct {
    connection_type: ?[]const u8 = null,
};

/// AnonymousIP represents a record in the GeoIP2-Anonymous-IP database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-Anonymous-IP-Test.json.
/// It helps protect your business by identifying proxy, VPN, hosting, and other anonymous IP addresses.
pub const AnonymousIP = struct {
    is_anonymous: bool = false,
    is_anonymous_vpn: bool = false,
    is_hosting_provider: bool = false,
    is_public_proxy: bool = false,
    is_residential_proxy: bool = false,
    is_tor_exit_node: bool = false,
};

/// AnonymousPlus represents a record in the GeoIP-Anonymous-Plus database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP-Anonymous-Plus-Test.json.
/// It extends AnonymousIP with additional fields like provider name and confidence scores.
pub const AnonymousPlus = struct {
    anonymizer_confidence: ?u16 = null,
    is_anonymous: bool = false,
    is_anonymous_vpn: bool = false,
    is_hosting_provider: bool = false,
    is_public_proxy: bool = false,
    is_residential_proxy: bool = false,
    is_tor_exit_node: bool = false,
    network_last_seen: ?[]const u8 = null,
    provider_name: ?[]const u8 = null,
};

/// DensityIncome represents a record in the GeoIP2-DensityIncome database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-DensityIncome-Test.json.
pub const DensityIncome = struct {
    average_income: ?u32 = null,
    population_density: ?u32 = null,
};

/// Domain represents a record in the GeoIP2-Domain database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-Domain-Test.json.
/// Look up the second level domain names associated with IPv4 and IPv6 addresses.
pub const Domain = struct {
    domain: ?[]const u8 = null,
};

/// IPRisk represents a record in the GeoIP2-IP-Risk database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-IP-Risk-Test.json.
/// It provides a risk score for an IP address along with anonymous IP indicators.
pub const IPRisk = struct {
    anonymizer_confidence: ?u16 = null,
    ip_risk: ?f64 = null,
    is_anonymous: bool = false,
    is_anonymous_vpn: bool = false,
    is_hosting_provider: bool = false,
    is_public_proxy: bool = false,
    is_residential_proxy: bool = false,
    is_tor_exit_node: bool = false,
    network_last_seen: ?[]const u8 = null,
    provider_name: ?[]const u8 = null,
};

/// StaticIPScore represents a record in the GeoIP2-Static-IP-Score database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-Static-IP-Score-Test.json.
/// It indicates how static or dynamic an IP address assignment is (0-99.99).
pub const StaticIPScore = struct {
    score: ?f64 = null,
};

/// UserCount represents a record in the GeoIP2-User-Count database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP2-User-Count-Test.json.
/// It provides estimated user counts for IP address ranges at various prefix lengths.
pub const UserCount = struct {
    ipv4_24: ?u32 = null,
    ipv4_32: ?u32 = null,
    ipv6_32: ?u32 = null,
    ipv6_48: ?u32 = null,
    ipv6_64: ?u32 = null,
};

/// Regions represents a record in the GeoIP-Regions database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP-Regions-Test.json.
/// It gives the country and subdivisions of an IP address with confidence scores,
/// and the alternate locations the address may belong to.
pub const Regions = struct {
    alternate_locations: ?collection.Array(Self.AlternateLocation) = null,
    country: Self.Country = .{},
    location: City.Location = .{},
    subdivisions: ?collection.Array(Self.Subdivision) = null,

    const Self = @This();
    pub const AlternateLocation = struct {
        country: Self.Country = .{},
        subdivisions: ?collection.Array(Self.Subdivision) = null,
    };
    pub const Country = struct {
        confidence: ?u16 = null,
        geoname_id: ?u32 = null,
        iso_code: ?[]const u8 = null,
    };
    pub const Subdivision = struct {
        confidence: ?u16 = null,
        geoname_id: ?u32 = null,
        iso_code: ?[]const u8 = null,
    };
};

/// ResidentialProxy represents a record in the GeoIP-Residential-Proxy database, for example,
/// https://github.com/maxmind/MaxMind-DB/blob/main/source-data/GeoIP-Residential-Proxy-Test.json.
/// It identifies residential proxy networks, with the provider, a confidence score,
/// and the date the network was last seen.
pub const ResidentialProxy = struct {
    anonymizer_confidence: ?u16 = null,
    network_last_seen: ?[]const u8 = null,
    provider_name: ?[]const u8 = null,
};
