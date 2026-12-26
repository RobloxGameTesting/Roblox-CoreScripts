local Types = require(script.Parent.Parent.Parent.Types)
local PresetTypes = require(script.Parent.PresetTypes)

local PresetContentModel = {}

function PresetContentModel.detailFromPreset(presetId: string, displayText: string, presetVersion: string?)
	return {
		fallbackText = displayText,
		presetId = presetId,
		presetVersion = presetVersion,
		displayText = displayText,
	}
end

function PresetContentModel.fromPreset(presetId: string, displayText: string, presetVersion: string?)
	return {
		preset = PresetContentModel.detailFromPreset(presetId, displayText, presetVersion),
	}
end

function PresetContentModel.draftFromPreset(presetId: string, displayText: string)
	return {
		preset = {
			presetId = presetId,
			displayText = displayText,
		},
	}
end

function PresetContentModel.getDetail(p)
	return p.preset
end

function PresetContentModel.getDraft(p)
	return p.preset
end

function PresetContentModel.fromDraft(p)
	local draft = PresetContentModel.getDraft(p)
	if draft == nil then
		return nil
	end
	return PresetContentModel.fromPreset(draft.presetId, draft.displayText, nil)
end

return PresetContentModel