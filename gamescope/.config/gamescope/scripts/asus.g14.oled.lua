-- ASUS Zephyrus G14 (2024) OLED: Samsung SDC ATNA40CU05-0.
-- Its HDR caps (ST2084 PQ, BT2020) are only in the EDID's DisplayID extension,
-- which isn't picked up, so declare them here. Values from that EDID block.
gamescope.config.known_displays.asus_g14_oled = {
    pretty_name = "ASUS Zephyrus G14 OLED (SDC ATNA40CU05)",
    hdr = {
        supported = true,
        force_enabled = false,      -- SDR content stays SDR
        eotf = gamescope.eotf.pq,   -- panel advertises SMPTE ST2084
        content_driven = true,      -- switch to HDR only for HDR content
        max_content_light_level = 617,
        max_frame_average_luminance = 400,
        min_content_light_level = 0.0005,
    },
    matches = function(display)
        if display.vendor == "SDC" and display.product == 0x419C then
            debug("[asus_g14_oled] Matched vendor: "..display.vendor.." product: "..display.product)
            return 5000
        end
        return -1
    end,
}
debug("Registered ASUS Zephyrus G14 OLED as a known display")
