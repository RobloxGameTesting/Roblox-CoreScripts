local PresetContentModel = require(script.Parent.Parent.ContentKinds.Preset.PresetContentModel)

local PresetContentModel2 = {}

function PresetContentModel2.fromPreset(p: string, p2: string, p3: string?)
	return PresetContentModel.fromPreset(p, p2, p3)
end

return PresetContentModel2