-- Animations : https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/

-- Courbes
hl.curve("linear",    { type = "bezier", points = { {0, 0},     {1, 1}     } })
hl.curve("quick",     { type = "bezier", points = { {0.15, 0},  {0.1, 1}   } })
hl.curve("smoothOut", { type = "bezier", points = { {0.36, 0},  {0.66, -0.56} } })
hl.curve("smoothIn",  { type = "bezier", points = { {0.25, 1},  {0.5, 1}   } })
hl.curve("overshoot", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.08} } })
hl.curve("glide",     { type = "bezier", points = { {0.22, 1},  {0.36, 1}  } })

-- Ressorts
hl.curve("easy",   { type = "spring", mass = 1, stiffness = 500, dampening = 35 })
hl.curve("bouncy", { type = "spring", mass = 1, stiffness = 320, dampening = 22 })

-- Fenêtres : apparition qui « pop » avec un léger rebond, déplacements sur ressort.
hl.animation({ leaf = "global",      enabled = true, speed = 4,  bezier = "quick" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4,  bezier = "overshoot", style = "popin 70%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3,  bezier = "smoothOut", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4,  spring = "bouncy" })

-- Fondus
hl.animation({ leaf = "fade",        enabled = true, speed = 5,  bezier = "smoothIn" })
hl.animation({ leaf = "fadeDim",     enabled = true, speed = 6,  bezier = "smoothIn" })

-- Bordure néon : transition de couleur, et dégradé qui tourne en boucle (~8 s par tour).
hl.animation({ leaf = "border",      enabled = true, speed = 8,  bezier = "linear" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 80, bezier = "linear", style = "loop" })

-- Calques (menus, popups) ; ceux de Noctalia gèrent leurs propres animations.
hl.animation({ leaf = "layersIn",    enabled = true, speed = 4,  bezier = "overshoot", style = "popin 90%" })
hl.animation({ leaf = "layersOut",   enabled = true, speed = 3,  bezier = "smoothOut", style = "fade" })

-- Espaces de travail : glissement avec fondu ; l'espace spécial arrive par le haut.
hl.animation({ leaf = "workspaces",          enabled = true, speed = 5, bezier = "glide",     style = "slidefade 15%" })
hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 4, bezier = "overshoot", style = "slidefadevert -30%" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 3, bezier = "smoothOut", style = "slidefadevert -30%" })
