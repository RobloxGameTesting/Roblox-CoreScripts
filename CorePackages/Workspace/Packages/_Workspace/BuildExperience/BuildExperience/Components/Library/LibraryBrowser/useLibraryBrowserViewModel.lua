local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local createBuildLibraryStore = require(BuildExperience.Stores.BuildLibrary.createBuildLibraryStore)
local LibraryCategories = require(script.Parent.Parent.LibraryCategories)
local LibraryBrowserView = require(script.Parent.LibraryBrowserView)
local LibraryTypes = require(script.Parent.Parent.LibraryTypes)
local useLibraryStrings = require(script.Parent.Parent.useLibraryStrings)
local useLibraryItems = require(script.Parent.Parent.useLibraryItems)
local getFolderPreview = require(script.Parent.Parent.getFolderPreview)
local LibraryWorldCutoutView = require(script.Parent.Parent.LibraryWorldCutout.LibraryWorldCutoutView)
local useLibraryTilePlayback = require(script.Parent.Parent.useLibraryTilePlayback)
local getLibraryTileSoundId = require(script.Parent.Parent.getLibraryTileSoundId)
local FFlagBuildExperienceLibraryTilePlayback = require(BuildExperience.Flags.FFlagBuildExperienceLibraryTilePlayback)

local function useCarousel(library, signalState, p, query: string)
	local items, hasMore, fn = useLibraryItems(library, signalState, p, query, 6)
	local onScrollChanged = React.useCallback(function(scrollingFrame)
		if
			scrollingFrame.AbsoluteWindowSize.X > 0
			and scrollingFrame.AbsoluteCanvasSize.X > 0
			and scrollingFrame.CanvasPosition.X + scrollingFrame.AbsoluteWindowSize.X >= scrollingFrame.AbsoluteCanvasSize.X - 192
		then
			fn()
		end
	end, { fn })
	return { items = items, hasMore = hasMore, onScrollChanged = onScrollChanged }
end

local function useLibraryBrowserViewModel(data)
	local strings = useLibraryStrings()
	local signalState = SignalsReact.useSignalState(data.library.getItems)
	local query = data.query
	local model = useCarousel(data.library, signalState, "Model", query)
	local image = useCarousel(data.library, signalState, "Image", query)
	local sound = useCarousel(data.library, signalState, "Sound", query)
	local byItemKind = { Model = model, Image = image, Sound = sound }
	local list = {}
	for _, v in byItemKind do
		for _, item in v.items do
			table.insert(list, item)
		end
	end
	local status = data.isReady and "Ready" or "Loading"
	local libraryTilePlayback
	if FFlagBuildExperienceLibraryTilePlayback then
		local visibleSoundIds = {}
		for _, item in sound.items do
			local libraryTileSoundId = getLibraryTileSoundId(item)
			if libraryTileSoundId ~= nil then
				table.insert(visibleSoundIds, libraryTileSoundId)
			end
		end
		libraryTilePlayback = useLibraryTilePlayback({
			surface = "Browser",
			isOpen = data.isOpen ~= false,
			visibleSoundIds = visibleSoundIds,
		})
	end
	local categories = {}
	for _, v in LibraryCategories.fromItems(list, strings) do
		local entry = byItemKind[v.itemKind]
		local items = {}
		for _, item in entry.items do
			local libraryTileSoundId = if libraryTilePlayback ~= nil then getLibraryTileSoundId(item) else nil
			table.insert(items, {
				tileKey = `library-item-{item.id}`,
				itemId = item.id,
				itemKind = item.kind,
				isFolder = item.className == "Folder",
				folderPreview = getFolderPreview(item, signalState),
				displayName = item.displayName,
				unavailableText = strings.modelUnavailable,
				thumbnail = item.image,
				model = item.model,
				onActivated = if data.onOpenItem == nil and data.onOpenCategory == nil
					then nil
					else function()
						if item.className == "Folder" then
							if data.onOpenCategory ~= nil then
								data.onOpenCategory(item.kind, item.id, item.displayName, item.id)
							end
						elseif data.onOpenItem ~= nil then
							data.onOpenItem(item.id, item.kind)
						end
					end,
				isSoundPlaying = if libraryTilePlayback ~= nil and libraryTileSoundId ~= nil
					then libraryTilePlayback.playingSoundId == libraryTileSoundId
					else nil,

				onTogglePlayback = if libraryTilePlayback ~= nil and libraryTileSoundId ~= nil
					then function()
						libraryTilePlayback.onTogglePlayback(libraryTileSoundId)
					end
					else nil,
			})
		end

		local onOpenCategory = if data.onOpenCategory ~= nil
			then function()
				data.onOpenCategory(v.itemKind, v.key, v.title)
			end
			else nil
		table.insert(categories, {
			categoryKey = v.key,
			itemKind = v.itemKind,
			title = v.title,
			items = items,
			status = status,
			hasMore = entry.hasMore,
			onScrollChanged = entry.onScrollChanged,
			onOpenCategory = onOpenCategory,
		})
	end
	return {
		categories = categories,
		status = status,
		strings = strings,
		worldCutout = data.worldCutout,
	}
end

return useLibraryBrowserViewModel