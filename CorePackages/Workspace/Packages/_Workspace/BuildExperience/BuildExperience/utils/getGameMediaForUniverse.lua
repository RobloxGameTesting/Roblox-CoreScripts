local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local DataHydration = require(parent.DataHydration)
local getGameMediaStore = DataHydration.Game.getGameMediaStore

local function useGameMediaForUniverse(p: number)
	local state, setState = React.useState(getGameMediaStore().getAndFetchGameMedia(tostring(p)).data)

	React.useEffect(function()
		local effect = Signals.createEffect(function(p2)
			local fetchGameMedia = getGameMediaStore(p2).getAndFetchGameMedia(tostring(p))
			setState(fetchGameMedia.data(p2))
		end)
		return function()
			effect()
		end
	end, { p })

	local icon = React.useMemo(function()
		return string.format("rbxthumb://type=GameIcon&id=%d&w=512&h=512", p)
	end, { p })

	local thumbnails = React.useMemo(function()
		if not state then
			return {}
		end

		local result = {}
		for _, state2 in state do
			local mediaType = "image"

			local assetSource
			local videoId = tostring(state2.videoId or state2.imageId)
			if state2.videoId then
				mediaType = "video"
				assetSource = "rbxassetid://" .. tostring(state2.videoId)
			elseif state2.imageId then
				assetSource = "rbxassetid://" .. tostring(state2.imageId)
			else
				continue
			end

			table.insert(result, {
				id = videoId,
				mediaType = mediaType,
				assetSource = assetSource,
				assetResourceName = if state2.imageId then `assets/{state2.imageId}` else nil,
			})
		end
		return result
	end, { state })

	return {
		icon = icon,
		thumbnails = thumbnails,
	}
end

return useGameMediaForUniverse