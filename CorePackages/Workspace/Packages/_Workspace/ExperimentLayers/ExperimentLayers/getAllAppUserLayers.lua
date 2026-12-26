local ExperimentLayers = script:FindFirstAncestor("ExperimentLayers")
local parent = ExperimentLayers.Parent
local Dash = require(parent.Dash)
local AppUserLayers = require(script.Parent.AppUserLayers)

local defineFastString = game:DefineFastString("IxpNewLayersForRegistration", "")

local function findNextKey(set, key: string)
	if not set[key] then
		set[key] = true
		return key
	end

	for i = 2, 100 do
		local text = key .. "_" .. i
		if not set[text] then
			set[text] = true
			return text
		end
	end
	error("Exceeded max index for next key search: " .. key)
end

local function getAllAppUserLayers(p: string?)
	local text = p or defineFastString
	if #text == 0 then
		return AppUserLayers
	end

	local copy = Dash.copy(AppUserLayers)

	local set = {}
	local set2 = {}
	for k, key in copy do
		set[k] = true
		set2[key] = true
	end

	local parts = string.split(text, ",")
	parts = Dash.map(parts, Dash.trim)
	for _, part in parts do
		if not set2[part] then
			set2[part] = true
			local nextKey = findNextKey(set, part)
			copy[nextKey] = part
		end
	end

	return copy
end

return getAllAppUserLayers