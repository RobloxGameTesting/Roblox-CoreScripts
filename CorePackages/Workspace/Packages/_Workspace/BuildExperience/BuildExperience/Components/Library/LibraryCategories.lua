local BuildExperience = script:FindFirstAncestor("BuildExperience")
local createBuildLibraryStore = require(BuildExperience.Stores.BuildLibrary.createBuildLibraryStore)
local LibraryTypes = require(script.Parent.LibraryTypes)

local function fromItems(items, data)
	local result = {}
	for _, kind in { "Model", "Image", "Sound" } do
		for _, item in items do
			if item.kind == kind then
				local key = kind == "Model" and "Models" or kind == "Image" and "Images" or "Sounds"
				local title
				if kind == "Model" then
					title = data.model
				elseif kind == "Image" then
					title = data.image
				else
					title = data.sound
				end
				table.insert(result, {
					key = key,
					title = title,
					itemKind = item.kind,
				})
				break
			end
		end
	end
	return result
end

return { fromItems = fromItems }