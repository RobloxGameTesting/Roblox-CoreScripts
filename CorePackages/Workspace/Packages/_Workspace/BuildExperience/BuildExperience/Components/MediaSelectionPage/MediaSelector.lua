local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AppComposition = require(parent.AppComposition)
local Promise = require(parent.Promise)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local useCompositionLayout = AppComposition.useCompositionLayout

local ScrollView = Foundation.ScrollView
local View = Foundation.View

local SignalsReact = require(parent.SignalsReact)

local DataHydration = require(parent.DataHydration)
local getGameMediaStore = DataHydration.Game.getGameMediaStore
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)

local createGalleryCaptureSource = require(parent.Moments.createGalleryCaptureSource)

local useTokens = Foundation.Hooks.useTokens
local getGameMediaForUniverse = require(BuildExperience.utils.getGameMediaForUniverse)
local useMediaUpdater = require(BuildExperience.utils.useMediaUpdater)

local uploadCaptureAsync = require(BuildExperience.utils.uploadCaptureAsync)
local getThumbnailUrlAsync = require(BuildExperience.utils.getThumbnailUrlAsync)
local createImageAssetAsync = require(BuildExperience.utils.createImageAssetAsync)

local CaptureSelectionView = require(script.Parent.CaptureSelectionView)
local FilmstripSlot = require(script.Parent.FilmstripSlot)
local MediaPreview = require(script.Parent.MediaPreview)
local types = require(script.Parent.types)

local FFlagMediaSelectorErrorLogging = require(BuildExperience.Flags.FFlagMediaSelectorErrorLogging)

local formatError = require(BuildExperience.utils.formatError)
local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED

local function IconThumbnailsEditor(props)
	local compositionLayout = useCompositionLayout()
	local localization = useLocalization({
		captureLibrary = LocalizationStrings.MEDIA_SELECTION_CAPTURE_LIBRARY,
		delete = LocalizationStrings.MEDIA_SELECTION_DELETE,
	})

	local localization2 =
		if FFlagMediaSelectorErrorLogging then useLocalization({ mediaError = "Feature.Moments.Label.Error" }) else nil

	local captureLibrary = localization.captureLibrary
	local delete = localization.delete
	local gameMedia = getGameMediaForUniverse(props.universeId)
	local fetchSummary = React.useMemo(function()
		return UniverseConfiguration.getUniverseConfigurationStore().getAndFetchSummary(props.universeId)
	end, { props.universeId })
	local signalState = SignalsReact.useSignalState(fetchSummary.data)
	local rootPlaceId = if signalState then tostring(signalState.rootPlaceId) else nil

	local tokens = useTokens()
	local state, setState = React.useState(gameMedia.icon)
	local current, setCurrent = React.useState(gameMedia.thumbnails)
	local state2, setState2 = React.useState({ kind = "icon" })
	local state3, setState3 = React.useState(false)
	local state4, setState4 = React.useState(nil)
	local state5, setState5 = React.useState("editor")
	local state6, setState6 = React.useState(nil)
	local state7, setState7 = React.useState({})
	local title, setTitle = React.useState("")
	local ref = React.useRef(0)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(#gameMedia.thumbnails + 1)

	local ref4 = React.useRef(nil)
	if ref4.current == nil then
		ref4.current = createGalleryCaptureSource(nil, nil, { Enum.CaptureType.Screenshot })
	end

	local ref5 = React.useRef(current)
	ref5.current = current
	local ref6 = React.useRef(state)
	ref6.current = state

	local mediaUpdater = useMediaUpdater()

	React.useEffect(function()
		if ref.current ~= 0 then
			return
		end

		setCurrent(gameMedia.thumbnails)
	end, { gameMedia.thumbnails })

	React.useEffect(function()
		if ref.current == 0 then
			setState(gameMedia.icon)
		end
	end, { gameMedia.icon })

	local result = React.useMemo(function()
		local result = {}
		for _, v in current do
			table.insert(result, v)
		end
		return result
	end, { current })

	local flag = rootPlaceId ~= nil
	local v = #result < 10 and flag

	local id = if result[1] then result[1].id else nil

	local callback = React.useCallback(function(key: string, flag: boolean)
		setState7(function(p)
			local clone = table.clone(p)
			clone[key] = if flag then true else nil
			return clone
		end)
	end, {})

	local callback2 = React.useCallback(function()
		ref.current += 1
	end, {})

	local callback3 = React.useCallback(function()
		ref.current = math.max(0, ref.current - 1)
	end, {})

	local onClose = React.useCallback(function()
		setTitle("")
	end, {})

	local callback4 = React.useCallback(function(kind: string)
		local items = {}
		if flag then
			table.insert(items, {
				id = "capture_library",
				text = captureLibrary,
				icon = "icons/common/image",
			})
		end

		if kind ~= "icon" and kind ~= id and kind ~= "empty" then
			table.insert(items, {
				id = "delete",
				text = delete,
				icon = "icons/common/trash",
			})
		end

		return { { items = items } }
	end, { flag, captureLibrary, delete, id })

	local callback5 = React.useCallback(function(kind: string)
		if state7[kind] or ref2.current and kind ~= "icon" and kind ~= "empty" then
			return
		end
		setState4(kind)
		setState3(true)
	end, { state7 })

	local onMenuActivated = React.useCallback(
		function(kind: string)
			setState3(false)
			if ref2.current and state4 ~= "icon" and state4 ~= "empty" then
				return
			end

			if kind == "capture_library" and flag then
				setState6(state4)
				setState5("captureSelection")
			elseif kind == "delete" then
				local state = state4
				if state == nil or rootPlaceId == nil or state7[state] then
					return
				end

				local foundKey
				local found
				for k, v in current do
					if v.id == state then
						foundKey = k
						found = v
						break
					end
				end
				if foundKey == nil or found == nil then
					return
				end

				local found2 = found
				if not found2.assetResourceName then
					return
				end
				local assetResourceName = found2.assetResourceName
				ref2.current = true
				callback2()
				callback(state, true)
				setCurrent(function(items)
					local result = {}
					for _, item in items do
						if item.id ~= state then
							table.insert(result, item)
						end
					end
					return result
				end)
				if state2.kind == "thumbnail" and state2.id == state then
					setState2({ kind = "icon" })
				end

				mediaUpdater.removePreview(rootPlaceId, assetResourceName)
					:andThen(function()
						getGameMediaStore().fetchGameMedia(tostring(props.universeId))
					end)
					:catch(function(err)
						if FFlagMediaSelectorErrorLogging then
							warn(`[BuildExperience] MediaSelector delete failed: {formatError(err)}`)
							setTitle(localization2.mediaError)
						end
						setCurrent(function(items)
							for _, item in items do
								if item.id == state then
									return items
								end
							end
							local clone = table.clone(items)
							table.insert(clone, math.min(foundKey, #clone + 1), found2)
							return clone
						end)
					end)
					:finally(function()
						ref2.current = false
						callback(state, false)
						callback3()
					end)
			end
		end,
		{
			state4,
			state2,
			current,
			mediaUpdater,
			rootPlaceId,
			flag,
			state7,
			callback2,
			callback3,
			callback,
			localization2,
			props.universeId,
		}
	)

	local onMenuClose = React.useCallback(function()
		setState3(false)
	end, {})

	local onSelect = React.useCallback(function()
		setState2({ kind = "icon" })
	end, {})

	local callback6 = React.useCallback(function(id: string)
		setState2({ kind = "thumbnail", id = id })
	end, {})

	local callback7 = React.useCallback(function()
		callback5("icon")
	end, { callback5 })

	local callback8 = React.useCallback(function()
		callback5("empty")
	end, { callback5 })

	local callback9 = React.useCallback(function(p)
		callback5(p)
	end, { callback5 })

	local onCaptureConfirmed = React.useCallback(
		function(p)
			local state = state6
			if state == nil or rootPlaceId == nil or state7[state] then
				return
			end

			setState5("editor")
			setState6(nil)

			local foundKey
			local found
			if state ~= "icon" and state ~= "empty" then
				for k, v in ref5.current do
					if v.id == state then
						foundKey = k
						found = v
						break
					end
				end
				if foundKey == nil or found == nil then
					return
				end
				if not found.assetResourceName then
					return
				end
			end

			local id

			if state == "empty" then
				id = `thumbnail_pending_{ref3.current}`
				ref3.current += 1
			else
				id = state
			end

			callback2()
			callback(id, true)

			if state == "icon" then
				setState2({ kind = "icon" })
			elseif state == "empty" then
				setCurrent(function(p)
					local clone = table.clone(p)
					table.insert(clone, {
						id = id,
						mediaType = "image",
						assetSource = nil,
					})
					return clone
				end)
				setState2({ kind = "thumbnail", id = id })
			else
				setCurrent(function(p)
					local clone = table.clone(p)
					for k, v in clone do
						if v.id == state then
							clone[k] = {
								id = v.id,
								mediaType = "image",
								assetSource = nil,
							}
							break
						end
					end
					return clone
				end)
			end

			local promise = uploadCaptureAsync(p)
				:andThen(function(p)
					return getThumbnailUrlAsync(p.assetId)
				end)
				:andThen(function(p)
					if typeof(p) == "table" and p.status == "in_review" then
						return Promise.reject({
							code = "IN_REVIEW",
							message = "Capture is under moderation review",
						})
					end
					local imageUrl = p.imageUrl

					local v
					if signalState then
						v = {
							creatorType = signalState.creatorType,
							creatorTargetId = signalState.creatorTargetId,
						}
					end

					return createImageAssetAsync(imageUrl, nil, state == "icon", v):andThen(function(p)
						return {
							imageAssetId = tostring(p.assetId),
							displayUrl = imageUrl,
						}
					end)
				end)

			local promise2 = promise:andThen(function(p)
				return p.imageAssetId
			end)

			local v
			if state == "icon" then
				v = mediaUpdater.setIcon(rootPlaceId, promise2)
			elseif state == "empty" then
				v = mediaUpdater.addPreview(rootPlaceId, promise2)
			else
				v = mediaUpdater.replacePreview(
					rootPlaceId,
					promise2,
					found.assetResourceName
				)
			end

			v:andThen(function()
				return promise
			end)
				:andThen(function(p)
					if state == "icon" then
						setState(p.displayUrl)
					else
						local imageAssetId = p.imageAssetId
						setCurrent(function(p2)
							local clone = table.clone(p2)
							for k, v in clone do
								if v.id == id then
									clone[k] = {
										id = imageAssetId,
										mediaType = "image",
										assetSource = p.displayUrl,
										assetResourceName = `assets/{p.imageAssetId}`,
									}
									break
								end
							end
							return clone
						end)
						setState2(function(p)
							if p.kind == "thumbnail" and p.id == id then
								return { kind = "thumbnail", id = imageAssetId }
							end
							return p
						end)
					end
					getGameMediaStore().fetchGameMedia(tostring(props.universeId))
				end)
				:catch(function(err)
					if FFlagMediaSelectorErrorLogging then
						warn(`[BuildExperience] MediaSelector upload failed: {formatError(err)}`)
						setTitle(localization2.mediaError)
					end
					if state == "icon" then
						return
					elseif state == "empty" then
						setCurrent(function(items)
							local result = {}
							for _, item in items do
								if item.id ~= id then
									table.insert(result, item)
								end
							end
							return result
						end)
						setState2(function(p)
							if p.kind == "thumbnail" and p.id == id then
								return { kind = "icon" }
							end
							return p
						end)
					else
						local currentFound = found
						setCurrent(function(p)
							local clone = table.clone(p)
							for k, v in clone do
								if v.id == id then
									clone[k] = currentFound
									break
								end
							end
							return clone
						end)
					end
				end)
				:finally(function()
					callback(id, false)
					callback3()
				end)
		end,
		{
			state6,
			mediaUpdater,
			rootPlaceId,
			signalState,
			state7,
			callback2,
			callback3,
			callback,
			localization2,
			props.universeId,
		}
	)

	local callback10 = React.useCallback(function()
		setState5("editor")
		setState6(nil)
	end, {})

	React.useEffect(function()
		local backHandlerRef = props.backHandlerRef
		if backHandlerRef then
			backHandlerRef.current = if state5 == "captureSelection" then callback10 else nil
		end
		return function()
			if backHandlerRef then
				backHandlerRef.current = nil
			end
		end
	end, { state5, callback10, props.backHandlerRef })

	local result2 = React.useMemo(function()
		if not state4 then
			return { { items = {} } }
		end
		return callback4(state4)
	end, { state4, callback4 })

	if state5 == "captureSelection" then
		return (React.createElement(CaptureSelectionView, {
			captureSource = ref4.current,
			onCaptureConfirmed = onCaptureConfirmed,
		}))
	end

	local mediaType
	local assetSource
	local isIcon = false
	local isLoading = false

	if state2.kind == "icon" then
		isIcon = true
		assetSource = state
		mediaType = "image"
		isLoading = state7.icon or false
	elseif state2.kind == "thumbnail" then
		for _, v2 in result do
			if v2.id == state2.id then
				mediaType = v2.mediaType
				assetSource = v2.assetSource
				isLoading = state7[v2.id] or false
				break
			end
		end
	end

	local children = ({})

	local isIcon2 = state3 and state4 == "icon"
	children.IconSlot = React.createElement(FilmstripSlot, {
		aspectRatio = "square",
		mediaType = "image",
		assetSource = state,
		isFilled = true,
		isSelected = state2.kind == "icon",
		isLoading = state7.icon or false,
		isMenuOpen = isIcon2,
		menuItems = if isIcon2 then result2 else nil,
		onMenuActivated = onMenuActivated,
		onMenuClose = onMenuClose,
		onSelect = onSelect,
		onEditPressed = if flag then callback7 else nil,
		LayoutOrder = 1,
	})

	for i, v2 in result do
		local id2 = v2.id
		local isSelected = state2.kind == "thumbnail" and state2.id == id2
		local isMenuOpen = state3 and state4 == id2

		children[id2] = React.createElement(FilmstripSlot, {
			aspectRatio = "wide",
			mediaType = v2.mediaType,
			assetSource = v2.assetSource,
			isFilled = true,
			isSelected = isSelected,
			isLoading = state7[id2] or false,
			isMenuOpen = isMenuOpen,
			menuItems = if isMenuOpen then result2 else nil,
			onMenuActivated = onMenuActivated,
			onMenuClose = onMenuClose,
			onSelect = function()
				callback6(id2)
			end,
			onEditPressed = if flag or id2 ~= id
				then function()
					callback9(id2)
				end
				else nil,

			LayoutOrder = i + 1,
		})
	end

	if v then
		local isEmpty = state3 and state4 == "empty"
		children.EmptySlot = React.createElement(FilmstripSlot, {
			aspectRatio = "wide",
			mediaType = nil,
			assetSource = nil,
			isFilled = false,
			isSelected = false,
			isMenuOpen = isEmpty,
			menuItems = if isEmpty then result2 else nil,
			onMenuActivated = onMenuActivated,
			onMenuClose = onMenuClose,
			onSelect = callback8,
			onEmptySlotPressed = callback8,
			LayoutOrder = #result + 2,
		})
	end

	return React.createElement(
		View,
		{ tag = "col gap-xlarge size-full" },
		{
			ErrorSnackbar = if FFlagMediaSelectorErrorLogging and title ~= ""
				then React.createElement(
					View,
					{ tag = "row align-x-center size-full-0 auto-y padding-x-large", LayoutOrder = 0 },
					{
						Snackbar = React.createElement(Snackbar_DEPRECATED, {
							title = title,
							onClose = onClose,
							testId = "MediaSelector.error-snackbar",
						}),
					}
				)
				else nil,

			Preview = React.createElement(View, {
				tag = {
					["align-x-center align-y-center fill size-full-0"] = true,
					["composition-content-body padding-y-xxlarge"] = true,
				},
				LayoutOrder = 1,
				testId = "MediaSelector.Preview",
			}, {
				PreviewContent = React.createElement(MediaPreview, {
					mediaType = mediaType,
					assetSource = assetSource,
					isIcon = isIcon,
					isLoading = isLoading,
				}),
			}),
			Filmstrip = React.createElement(ScrollView, {
				tag = "size-full-0 auto-y",
				padding = {
					top = UDim.new(0, tokens.Padding.XXLarge),
					bottom = UDim.new(0, tokens.Padding.XXLarge),
					left = UDim.new(0, compositionLayout.margin),
					right = UDim.new(0, compositionLayout.margin),
				},
				LayoutOrder = 2,
				testId = "MediaSelector.Filmstrip",
				layout = {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, tokens.Gap.Medium),
				},
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.X,
					CanvasSize = UDim2.new(0, 0, 1, 0),
					ScrollingDirection = Enum.ScrollingDirection.X,
					scrollBarVisibility = Foundation.Enums.Visibility.None,
				},
			}, children),
		}
	)
end

return IconThumbnailsEditor