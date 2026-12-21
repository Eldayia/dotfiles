-- Apparence : verre dépoli, néons de la palette (voir colors.lua).
-- Les effets avancés (glow, aurora, wobble, motion blur) sont ceux de Hyprland 0.57.

-- Dégradé néon : mauve → pink → sapphire → mauve, mis en rotation par
-- l'animation « borderangle » (animations.lua).
local neon = {
    colors = {
        color("primary", 0.7), color("tertiary", 0.7), color("secondary", 0.7), color("primary", 0.7),
    },
    angle = 45,
}

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 6,
        border_size = 2,
        extend_border_grab_area = 12,
        resize_on_border = true,
        col = {
            active_border = neon,
            inactive_border = {
                colors = { color("outline_variant", 0.67), color("surface_container", 0.53) },
                angle = 45,
            },
        },
    },
    group = {
        col = {
            border_active = neon,
            border_inactive = color("outline_variant", 0.67),
            border_locked_active = { colors = { color("error"), color("tertiary") }, angle = 45 },
            border_locked_inactive = color("outline_variant", 0.67),
        },
        groupbar = {
            font_family = "JetBrainsMono Nerd Font",
            font_size = 10,
            font_weight_active = 700,
            height = 18,
            indicator_height = 0,
            gradients = true,
            rounding = 8,
            gradient_rounding = 8,
            blur = true,
            text_color = color("on_primary"),
            text_color_inactive = color("on_surface"),
            col = {
                active = color("primary", 0.85),
                inactive = color("surface_container", 0.75),
                locked_active = color("error", 0.85),
                locked_inactive = color("surface_container", 0.75),
            },
        },
    },
    decoration = {
        rounding = 14,
        rounding_power = 2.6, -- un peu plus « squircle » qu'un quart de cercle
        active_opacity = 0.97,
        inactive_opacity = 0.88,
        fullscreen_opacity = 1,
        dim_special = 0.45,

        -- Halo néon autour de la fenêtre active, ombre sombre pour les autres.
        shadow = {
            enabled = true,
            range = 26,
            render_power = 3,
            color = color("primary", 0.25),
            color_inactive = color("11111b", 0.67),
        },

        -- Liseré lumineux à l'intérieur du bord de la fenêtre active.
        glow = {
            enabled = true,
            range = 6,
            render_power = 3,
            color = color("tertiary", 0.12),
            color_inactive = color("surface", 0),
        },

        -- Flou « aurora » : rideaux de lumière animés aux couleurs de la palette.
        blur = {
            enabled = true,
            variant = "aurora",
            size = 8,
            passes = 3,
            noise = 0.02,
            contrast = 0.95,
            brightness = 0.9,
            vibrancy = 0.3,
            vibrancy_darkness = 0.2,
            popups = true,
            special = true,
            aurora = {
                speed = 0.6,
                intensity = 0.3,
                color1 = color("tertiary", 0.35),
                color2 = color("secondary", 0.45),
            },
        },

        motion_blur = { enabled = true, samples = 7 },
        wobble = { enabled = true, intensity = 0.12, stiffness = 220, damping = 14 },
    },
})
