local FFlagAXBackgroundsRoot = require(script.Parent.FFlagAXBackgroundsRoot)
local FFlagAXBackgroundsCustomizeHydration = require(script.Parent.FFlagAXBackgroundsCustomizeHydration)

local FFlagAXBackgroundGenerationResultActionButtons = require(script.Parent.FFlagAXBackgroundGenerationResultActionButtons)

local defineFastFlag = game:DefineFastFlag("AXBackgroundGenerationV2", false)

local defineFastFlag2 = game:DefineFastFlag("AXBackgroundGenerationBuildGate", false)

return (defineFastFlag or defineFastFlag2 or FFlagAXBackgroundGenerationResultActionButtons)
	and FFlagAXBackgroundsRoot
	and FFlagAXBackgroundsCustomizeHydration