local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local LibraryTypes = require(script.Parent.LibraryTypes)

local v = {
	title = LocalizationStrings.LIBRARY_TITLE,
	empty = LocalizationStrings.LIBRARY_EMPTY,
	image = LocalizationStrings.LIBRARY_IMAGES_2D,
	sound = LocalizationStrings.LIBRARY_SOUNDS,
	modelUnavailable = LocalizationStrings.LIBRARY_MODEL_UNAVAILABLE,
	searchPlaceholder = LocalizationStrings.LIBRARY_SEARCH_PLACEHOLDER,
}
local v2 = {
	model = { LocalizationStrings.LIBRARY_OBJECTS_3D, "3D Objects" },
	object = { LocalizationStrings.LIBRARY_OBJECT, "Object" },
	world = { LocalizationStrings.LIBRARY_WORLD, "World" },
	searchEmpty = { LocalizationStrings.LIBRARY_SEARCH_EMPTY, "No search results found" },
	selectAll = { LocalizationStrings.LIBRARY_SELECT_ALL, "Select all" },
	selectFirst = { LocalizationStrings.LIBRARY_SELECT_FIRST, "Select first {count}" },
}

local function useLibraryStrings()
	local localization = Localization.Hooks.useLocalization(v)
	local localizationRoact = React.useContext(Localization.LocalizationRoactContext)
	local clone = table.clone(localization)
	for k, v3 in v2 do
		local entry, entry2 = v3[1], v3[2]
		local success, result = pcall(function()
			assert(localizationRoact ~= nil, "Library localization context is unavailable")
			return localizationRoact:Format(entry)
		end)
		clone[k] = if success and type(result) == "string" and result ~= "" and result ~= entry then result else entry2
	end

	local ref = React.useRef(clone)
	for k, v3 in clone do
		if ref.current[k] ~= v3 then
			ref.current = clone
			break
		end
	end
	return ref.current
end

return useLibraryStrings