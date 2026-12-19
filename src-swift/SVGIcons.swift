import Cocoa

enum SVGIcons {
    static func fromSVG(_ svg: String, size: NSSize = NSSize(width: 16, height: 16), isTemplate: Bool = true) -> NSImage {
        guard let data = svg.data(using: .utf8), let image = NSImage(data: data) else {
            return NSImage(size: size)
        }
        image.size = size
        image.isTemplate = isTemplate
        return image
    }

    // 1. Menu Bar Item Icon (18x18, Precision Apple App Store compass 'A' glyph)
    static var menuBarIcon: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="#000000" stroke-width="1.35" stroke-linecap="round" stroke-linejoin="round">
          <rect x="1.5" y="1.5" width="15" height="15" rx="3.8"/>
          <path d="M5.5 13.2L9 4.8l3.5 8.4"/>
          <path d="M6.8 10.2h4.4"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 18, height: 18), isTemplate: true)
    }

    // 2. High-end Brand Logo for Window Header (44x44, Deep Obsidian Squircle with Crisp Vector 'A')
    static var brandLogo: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" viewBox="0 0 44 44" fill="none">
          <rect x="1" y="1" width="42" height="42" rx="10" fill="#111113"/>
          <rect x="1" y="1" width="42" height="42" rx="10" stroke="#2C2C2E" stroke-width="0.8"/>
          <path d="M13.5 32.5L22 11.5l8.5 21" stroke="#FFFFFF" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>
          <path d="M16.5 24.5h11" stroke="#FFFFFF" stroke-width="2.6" stroke-linecap="round"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 44, height: 44), isTemplate: false)
    }

    // 3. Retina Status Dot with Subtle Ambient Halo (12x12)
    static func statusDot(isOnline: Bool, isConfigured: Bool) -> NSImage {
        let coreColor: String
        let haloColor: String

        if !isOnline {
            coreColor = "#8E8E93" // Inactive neutral gray
            haloColor = "#8E8E93"
        } else if isConfigured {
            coreColor = "#34C759" // Apple Green
            haloColor = "#34C759"
        } else {
            coreColor = "#FF9500" // Apple Amber Warning
            haloColor = "#FF9500"
        }

        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="12" height="12" viewBox="0 0 12 12" fill="none">
          <circle cx="6" cy="6" r="4.8" fill="\(haloColor)" fill-opacity="0.22"/>
          <circle cx="6" cy="6" r="3.2" fill="\(coreColor)"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 12, height: 12), isTemplate: false)
    }

    // 4. Settings Gear (15x15, Apple SF-style 6-tooth concentric gear)
    static var gear: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <circle cx="12" cy="12" r="3.5"/>
          <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 15, height: 15), isTemplate: true)
    }

    // 5. Documentation / Book (15x15, Clean notebook / manual symbol)
    static var book: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/>
          <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/>
          <path d="M8 7h8"/>
          <path d="M8 11h6"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 15, height: 15), isTemplate: true)
    }

    // 6. Copy / Clipboard (14x14, Rounded dual-sheet clipboard)
    static var copy: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <rect x="8" y="8" width="13" height="13" rx="2.5"/>
          <path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 14, height: 14), isTemplate: true)
    }

    // 7. Restart / Reload (14x14, 270-degree circular reload glyph)
    static var refresh: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <path d="M21 12a9 9 0 1 1-2.64-6.36L21 8"/>
          <polyline points="21 3 21 8 16 8"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 14, height: 14), isTemplate: true)
    }

    // 8. Quit / Power (14x14, Classic IEC Standby Power circle)
    static var power: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <path d="M18.36 6.64a9 9 0 1 1-12.73 0"/>
          <line x1="12" y1="2" x2="12" y2="12"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 14, height: 14), isTemplate: true)
    }

    // 9. Terminal / CLI Console (14x14, Mini macOS Terminal window with command prompt)
    static var terminal: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <rect x="2" y="3" width="20" height="18" rx="3.5"/>
          <path d="M6 10l3.5 2.5L6 15"/>
          <path d="M12 15h6"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 14, height: 14), isTemplate: true)
    }

    // 10. Network / SSE Server Stream (14x14, Globe with longitude & latitude)
    static var network: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <circle cx="12" cy="12" r="9"/>
          <line x1="3.6" y1="9" x2="20.4" y2="9"/>
          <line x1="3.6" y1="15" x2="20.4" y2="15"/>
          <path d="M12 3a15.3 15.3 0 0 1 4 9 15.3 15.3 0 0 1-4 9 15.3 15.3 0 0 1-4-9 15.3 15.3 0 0 1 4-9z"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 14, height: 14), isTemplate: true)
    }

    // 11. External Link Arrow (12x12, Angled top-right portal arrow)
    static var externalLink: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/>
          <polyline points="15 3 21 3 21 9"/>
          <line x1="10" y1="14" x2="21" y2="3"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 12, height: 12), isTemplate: true)
    }

    // 12. Success Checkmark (14x14, Precision Apple Green check)
    static var check: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#34C759" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
          <polyline points="20 6 9 17 4 12"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 14, height: 14), isTemplate: false)
    }

    // 13. Security Key / Passkey (14x14, Digital cryptographic key)
    static var key: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <circle cx="7.5" cy="15.5" r="4.5"/>
          <path d="M11 12l8.5-8.5a1.5 1.5 0 0 1 2.12 0l.88.88a1.5 1.5 0 0 1 0 2.12L20 9l-2-2-1.5 1.5"/>
          <path d="M15.5 13.5L14 12"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 14, height: 14), isTemplate: true)
    }

    // 14. Tools Grid Matrix (14x14, 2x2 Modular Tool Blocks)
    static var tools: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <rect x="3" y="3" width="7" height="7" rx="1.5"/>
          <rect x="14" y="3" width="7" height="7" rx="1.5"/>
          <rect x="14" y="14" width="7" height="7" rx="1.5"/>
          <rect x="3" y="14" width="7" height="7" rx="1.5"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 14, height: 14), isTemplate: true)
    }

    // 15. Search Glass (14x14, Apple SF-style magnifying glass)
    static var search: NSImage {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <circle cx="11" cy="11" r="7"/>
          <line x1="21" y1="21" x2="16.2" y2="16.2"/>
        </svg>
        """
        return fromSVG(svg, size: NSSize(width: 14, height: 14), isTemplate: true)
    }
}
