local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)

local EditProfileImageAnalytics = require(AvatarExperienceProfilePictureEditor.Analytics.EditProfileImageAnalytics)

local AvatarEditorService = game:GetService("AvatarEditorService")

local function getEmoteLabel(p) -- 1 equivalent call inferred from this helper
	local name = p.Name or p.name
	if typeof(name) == "string" and name ~= "" then
		return name
	end

	return ""
end

local function getCurrentPageItems(object)
	local currentPageItems = {}
	for _, item in object:GetCurrentPage() do
		table.insert(currentPageItems, {
			id = tostring(item.AssetId),
			label = getEmoteLabel(item), -- inferred equivalent call
		})
	end
	return currentPageItems
end

local function useOwnedEmotes()
	local emoteItems, setEmoteItems = React.useState({})
	local isLoading, setIsLoading = React.useState(true)
	local hasError, setHasError = React.useState(false)
	local hasMoreEmotes, setHasMoreEmotes = React.useState(false)
	local isLoadingMoreEmotes, setIsLoadingMoreEmotes = React.useState(false)
	local hasLoadMoreError, setHasLoadMoreError = React.useState(false)
	local state, setState = React.useState(0)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)

	local markEmoteOwned = React.useCallback(function(id: string, label: string?)
		setEmoteItems(function(items)
			for _, item in items do
				if item.id == id then
					return items
				end
			end

			return Cryo.List.join({
				{
					id = id,
					label = label or "",
				},
			}, items)
		end)
	end, {})

	local refetch = React.useCallback(function()
		ref.current = nil
		ref2.current = false
		setIsLoading(true)
		setHasError(false)
		setHasMoreEmotes(false)
		setIsLoadingMoreEmotes(false)
		setHasLoadMoreError(false)
		setState(function(x)
			return x + 1
		end)
	end, {})

	local onMoreEmotes = React.useCallback(function()
		local current = ref.current
		if current == nil or current.IsFinished or ref2.current then
			return
		end

		ref2.current = true
		setIsLoadingMoreEmotes(true)
		setHasLoadMoreError(false)
		task.spawn(function()
			local success, result = pcall(function()
				current:AdvanceToNextPageAsync()
				return getCurrentPageItems(current)
			end)

			ref2.current = false
			setIsLoadingMoreEmotes(false)
			if success then
				setEmoteItems(function(p)
					return Cryo.List.join(p, result)
				end)
				setHasMoreEmotes(not current.IsFinished)
			else
				setHasLoadMoreError(true)
			end
		end)
	end, {})

	React.useEffect(function()
		local flag = false
		ref.current = nil
		ref2.current = false
		setIsLoadingMoreEmotes(false)
		setHasLoadMoreError(false)

		task.spawn(function()
			local success, result = pcall(function()
				local inventoryAsync = AvatarEditorService:GetInventoryAsync({ Enum.AvatarAssetType.EmoteAnimation })
				return {
					items = getCurrentPageItems(inventoryAsync),
					pageObject = inventoryAsync,
				}
			end)

			if flag then
				return
			end

			if success then
				ref.current = result.pageObject
				setEmoteItems(result.items)
				setHasMoreEmotes(not result.pageObject.IsFinished)
			else
				EditProfileImageAnalytics.logFetchFailure({ assetType = "emotes" })
				setHasError(true)
				setHasMoreEmotes(false)
			end
			setIsLoading(false)
		end)

		return function()
			flag = true
		end
	end, { state })

	return {
		emoteItems = emoteItems,
		isLoading = isLoading,
		hasError = hasError,
		refetch = refetch,
		onMoreEmotes = onMoreEmotes,
		hasMoreEmotes = hasMoreEmotes,
		isLoadingMoreEmotes = isLoadingMoreEmotes,
		hasLoadMoreError = hasLoadMoreError,
		markEmoteOwned = markEmoteOwned,
	}
end

return useOwnedEmotes