local FFlagAXSpawnEffects = require(script.Parent.FFlagAXSpawnEffects)
local FFlagAXTooltipAlignAndMaxWidth = require(script.Parent.FFlagAXTooltipAlignAndMaxWidth)

return game:DefineFastFlag("AXSpawnEffectsTileTooltip", false)
	and FFlagAXSpawnEffects
	and FFlagAXTooltipAlignAndMaxWidth