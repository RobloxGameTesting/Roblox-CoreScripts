local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local UserGameSettings = UserSettings():GetService("UserGameSettings")
local UserInputService = game:GetService("UserInputService")

local AppCommonLib = require(parent.AppCommonLib)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useScreenSize = RobloxAppHooks.useScreenSize
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useSignal = RoactUtils.Hooks.useSignal

local CaptureType = require(Package.Enums.CaptureType)
local CarouselItem = require(Package.Components.CapturesCarousel.CarouselItem)
local CarouselNavArrow = require(Package.Components.CapturesCarousel.CarouselNavArrow)
local CarouselScrolled = require(Package.Thunks.CarouselScrolled)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local getClosestItemToCenter = require(Package.Utils.getClosestItemToCenter)
local Types = require(Package.Types)
local useAnalytics = require(Package.Analytics.useAnalytics)
local useCarouselController = require(Package.Hooks.useCarouselController)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)
local FFlagCapturesCarouselMomentsButton = require(Package.Flags.FFlagCapturesCarouselMomentsButton)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local function getMargins(p: Vector2, screenSize: Vector2): (number, number) -- 1 equivalent call inferred from this helper
	local x = (screenSize - p).X

	if x % 2 == 0 then
		local halfX = x / 2
		return halfX, halfX
	end

	local halfX = math.floor(x / 2)
	return halfX + 1, halfX
end

local function getTouchScrollingEnabled() -- 1 equivalent call inferred from this helper
	local platform = UserInputService:GetPlatform()
	local isIOS = platform == Enum.Platform.IOS or platform == Enum.Platform.Android
	local touchEnabled = UserInputService.TouchEnabled
	local reducedMotion = UserGameSettings.ReducedMotion
	return isIOS and touchEnabled and not reducedMotion
end

local function CapturesCarousel(props)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local screenSize = useScreenSize()
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(0)

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Captures
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Carousel.SelectedCaptureIndex
	end)

	local state3, setState3 = React.useState(result2)

	local ratio = screenSize.X / screenSize.Y
	local v = if ratio > 1 then 0.15 else 0.075

	local value = math.floor(screenSize.X * v)
	value = math.clamp(value, 50, 200)
	local imagePadding = math.floor(value * 0.2)

	local maxHeight = props.maxHeight
	local x = screenSize.X - value * 2

	local vector2 = Vector2.new(math.floor(x), math.floor(maxHeight))
	local xOffset = vector2.X * #result
	local margins, v2 = getMargins(vector2, screenSize) -- inferred equivalent call

	local callback = React.useCallback(function(p: number)
		if p < 1 or p > #result then
			return
		end

		local direction = p < result2 and Constants.CarouselDirection.Left or Constants.CarouselDirection.Right
		analytics.fireEvent(EventNames.CapturesCarouselScrolled, { direction = direction })
		dispatch(CarouselScrolled(p))
	end, { result, result2 })

	local carouselController = useCarouselController(vector2, result2, callback)

	local carouselRef = carouselController.carouselRef
	local carouselInputBegan = carouselController.carouselInputBegan
	local carouselInputEnded = carouselController.carouselInputEnded
	local deleteSelectedItem = carouselController.deleteSelectedItem
	local selectedItemFadeOutBinding = carouselController.selectedItemFadeOutBinding
	local postDeletionItemBinding = carouselController.postDeletionItemBinding
	local selectedItemRef = carouselController.selectedItemRef
	local setIsNavigationLocked = carouselController.setIsNavigationLocked

	local flag = state3 > 1
	local flag2 = state3 < #result
	local v3 = (flag or flag2) and not props.isDisabled

	React.useEffect(function()
		setIsNavigationLocked(not v3)
	end, { v3, setIsNavigationLocked })

	local callback2 = React.useCallback(function(p)
		deleteSelectedItem(p)
	end, { deleteSelectedItem })
	useSignal(props.deleteItemSignal, callback2)

	local callback3 = React.useCallback(function(p)
		local closestItemToCenter = getClosestItemToCenter(vector2, p)
		if closestItemToCenter ~= state3 then
			setState3(closestItemToCenter)
		end
	end, { vector2, state3, setState3 })

	local onMuteCallback = React.useCallback(function()
		analytics.fireEvent(EventNames.CapturesCarouselVideoMuteButtonActivated)
	end, {})

	local onExpandCallback = React.useCallback(function(p)
		setState(not state)
		setState2(p)
		if state then
			analytics.fireEvent(EventNames.CapturesCarouselVideoShrank)
		else
			analytics.fireEvent(EventNames.CapturesCarouselVideoExpanded)
		end
	end, { state })

	local isPlaybackPaused = if FFlagCapturesCarouselMomentsButton then props.isPlaybackPaused == true else nil

	local callback4 = React.useCallback(
		function(capture, itemIndex: number)
			if itemIndex > state3 + 3 or itemIndex < state3 - 3 then
				return nil
			end

			local flag = itemIndex == state3 - 1 or state3 == 1 and itemIndex == 2
			return React.createElement(CarouselItem, {
				capture = capture,
				fadeOutBinding = if itemIndex == result2 then selectedItemFadeOutBinding else nil,
				transitionBinding = if itemIndex == result2 then selectedItemFadeOutBinding
					elseif flag then postDeletionItemBinding
					else nil,

				imagePadding = imagePadding,
				isDisabled = if FFlagUseRbxstorageInGallery then props.isDisabled and result2 == itemIndex else nil,

				isPlaybackPaused = isPlaybackPaused,
				isSelected = result2 == itemIndex,
				itemIndex = itemIndex,
				itemSize = vector2,
				onExpandCallback = onExpandCallback,
				onMuteCallback = onMuteCallback,
				unfocusedSizeMultiplier = 0.8,
			})
		end,
		{
			vector2,
			state3,
			imagePadding,
			props.isDisabled,
			onExpandCallback,
			onMuteCallback,
			postDeletionItemBinding,
			result2,
			selectedItemFadeOutBinding,
			isPlaybackPaused,
		}
	)

	local children = React.useMemo(
		function()
			local children = {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
			}

			for layoutOrder, v in result do
				local key
				if FFlagEnableCapturesGalleryRetrievalCoreScript then
					key = tostring(v.CaptureTime.UnixTimestampMillis)
				elseif FFlagUseRbxstorageInGallery and v.type == CaptureType.Video then
					key = v.thumbnailKey
				else
					key = v.contentId
				end
				children[key] = React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = layoutOrder,
					Size = UDim2.fromOffset(vector2.X, vector2.Y),
					ref = if layoutOrder == result2 then selectedItemRef else nil,
					ZIndex = if state and state2 == layoutOrder then 2 else 1,
				}, { Item = callback4(v, layoutOrder) })
			end

			return children
		end,
		{ result, vector2, state2, state, callback4, result2 }
	)

	local yOffset = math.floor(vector2.Y * 0.8)

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, props.maxHeight),
		ZIndex = props.ZIndex,
	}, {
		AnimatedCarousel = React.createElement("ScrollingFrame", {
			BackgroundTransparency = 1,
			CanvasSize = UDim2.new(0, xOffset, 1, 0),
			ClipsDescendants = false,
			Position = UDim2.fromOffset(margins, 0),
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollingEnabled = not state and v3 and getTouchScrollingEnabled(), -- inferred equivalent call
			Size = UDim2.fromOffset(vector2.X, vector2.Y),
			[React.Change.CanvasPosition] = callback3,
			[React.Event.InputBegan] = carouselInputBegan,
			[React.Event.InputEnded] = carouselInputEnded,
			ref = carouselRef,
		}, children),

		LeftArrow = not state and flag and React.createElement(CarouselNavArrow, {
			direction = Constants.CarouselDirection.Left,
			isDisabled = props.isDisabled,
			Size = UDim2.fromOffset(margins - imagePadding, yOffset),
			ZIndex = 2,
		}),

		RightArrow = not state and flag2 and React.createElement(CarouselNavArrow, {
			direction = Constants.CarouselDirection.Right,
			isDisabled = props.isDisabled,
			Size = UDim2.fromOffset(v2 - imagePadding, yOffset),
			ZIndex = 2,
		}),
	})
end

return CapturesCarousel