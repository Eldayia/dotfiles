-- Palette du bureau : celle de Noctalia si elle a été générée, sinon Catppuccin Mocha.
--
-- Noctalia rend templates/hyprland-palette.lua (paquet noctalia) dans
-- ~/.cache/noctalia/hyprland-palette.lua à chaque changement de palette, puis
-- recharge Hyprland : bordures, ombres et flou suivent alors le thème du shell.

local fallback = {                -- Catppuccin Mocha, accents « néon Jinx »
    primary           = "cba6f7", -- mauve
    secondary         = "74c7ec", -- sapphire
    tertiary          = "f5c2e7", -- pink
    error             = "f38ba8", -- red
    surface           = "181825", -- mantle
    surface_container = "313244", -- surface0
    outline_variant   = "45475a", -- surface1
    on_surface        = "cdd6f4", -- text
    on_primary        = "11111b", -- crust
}

local cache = os.getenv("XDG_CACHE_HOME") or (os.getenv("HOME") .. "/.cache")
local ok, generated = pcall(dofile, cache .. "/noctalia/hyprland-palette.lua")

PALETTE = fallback
if ok and type(generated) == "table" then
    for key, value in pairs(generated) do
        if type(value) == "string" and value:match("^%x%x%x%x%x%x$") then
            PALETTE[key] = value
        end
    end
end

-- Couleur Hyprland depuis un nom de la palette (ou un hex) et une opacité 0..1.
function color(name, alpha)
    local hex = PALETTE[name] or name
    return string.format("rgba(%s%02x)", hex, math.floor((alpha or 1) * 255 + 0.5))
end
