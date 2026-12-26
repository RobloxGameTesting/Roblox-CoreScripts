local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local SignalsReact = require(parent.SignalsReact)

local LibraryCategories = require(script.Parent.Parent.LibraryCategories)
local LibraryCategoryView = require(script.Parent.LibraryCategoryView)
local createBuildLibraryStore = require(BuildExperience.Stores.BuildLibrary.createBuildLibraryStore)
local LibraryTypes = require(script.Parent.Parent.LibraryTypes)
local useLibraryStrings = require(script.Parent.Parent.useLibraryStrings)
local useLibraryItems = require(script.Parent.Parent.useLibraryItems)
local getFolderPreview = require(script.Parent.Parent.getFolderPreview)
local useLibraryTilePlayback = require(script.Parent.Parent.useLibraryTilePlayback)
local getLibraryTileSoundId = require(script.Parent.Parent.getLibraryTileSoundId)
local FFlagBuildExperienceLibraryTilePlayback = require(BuildExperience.Flags.FFlagBuildExperienceLibraryTilePlayback)

local function useLibraryCategoryViewModel(data)
	local libraryStrings = useLibraryStrings()
	local signalState = SignalsReact.useSignalState(data.library.getItems)
	local libraryItems, v, onLoadMore = useLibraryItems(
		data.library,
		signalState,
		data.itemKind,
		data.query,
		24,
		data.categoryKey,
		data.folderId
	)

	local libraryTilePlayback
	if FFlagBuildExperienceLibraryTilePlayback then
		local visibleSoundIds = {}
		for _, libraryItem in libraryItems do
			local libraryTileSoundId = getLibraryTileSoundId(libraryItem)
			if libraryTileSoundId ~= nil then
				table.insert(visibleSoundIds, libraryTileSoundId)
			end
		end
		libraryTilePlayback = useLibraryTilePlayback({
			surface = "Category",
			isOpen = data.isOpen ~= false,
			visibleSoundIds = visibleSoundIds,
		})
	end
	local items = {}
	for _, libraryItem in libraryItems do
		local libraryTileSoundId = if libraryTilePlayback ~= nil then getLibraryTileSoundId(libraryItem) else nil
		table.insert(items, {
			tileKey = `library-item-{libraryItem.id}`,
			itemId = libraryItem.id,
			itemKind = libraryItem.kind,
			isFolder = libraryItem.className == "Folder",
			folderPreview = getFolderPreview(libraryItem, signalState),
			displayName = libraryItem.displayName,
			unavailableText = libraryStrings.modelUnavailable,
			thumbnail = libraryItem.image,
			model = libraryItem.model,
			onActivated = function()
				if libraryItem.className == "Folder" then
					if data.onOpenCategory ~= nil then
						data.onOpenCategory(libraryItem.kind, libraryItem.id, libraryItem.displayName, libraryItem.id)
					end
				else
					data.onOpenItem(libraryItem.id, libraryItem.kind)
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

	return {
		items = items,
		status = data.isReady and "Ready" or "Loading",
		hasMore = data.isReady and v,
		strings = {
			empty = if data.query ~= "" then libraryStrings.searchEmpty else libraryStrings.empty,
		},
		onLoadMore = onLoadMore,
	}
end

return useLibraryCategoryViewModel