local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local CollectionViews = require(parent.CollectionViews)
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)

local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)

local MomentTile = require(script.Parent.MomentTile)
local MomentsCarouselMediaProvider = require(script.Parent.MomentsCarouselMediaProvider)
local getVisibleTileRange = require(script.Parent.getVisibleTileRange)
local isPlayableVideoMoment = require(script.Parent.isPlayableVideoMoment)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local Enums = require(ProfilePlatform.Common.Enums)
local FFlagProfileMomentSceneOutfitPoster = require(parent.SharedFlags).FFlagProfileMomentSceneOutfitPoster

local CollectionCarousel = CollectionViews.CollectionCarousel
local useNavigationFocus = Navigation.useNavigationFocus
local useTokens = Foundation.Hooks.useTokens

local function MomentsCarousel(props)
	local moments = props.moments
	local tokens = useTokens()
	local profileFormFactor = useProfileFormFactor()
	local isWide = profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide
	local navigationFocus = useNavigationFocus()
	local sideMargin, v = useDynamicSizeMargin()
	local state, setState = React.useState(0)

	local activeIndex, setActiveIndex = React.useState(1)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local numColumns = if isWide then 4 else 3
	local fractionalItemAmount = if isWide then nil else 0.2
	local onTileImpression = props.onTileImpression

	local ref4 = React.useRef({})

	local ref5 = React.useRef(nil)

	local result = React.useMemo(function(): boolean
		for _, moment in moments do
			if if FFlagProfileMomentSceneOutfitPoster then isPlayableVideoMoment(moment) else moment.metadata.captureType == Enum.CaptureType.Video then
				return true
			end
		end
		return false
	end, { moments })

	local moment = moments[activeIndex]

	local playbackActive
	if FFlagProfileMomentSceneOutfitPoster then
		playbackActive = moment ~= nil and isPlayableVideoMoment(moment)
	else
		playbackActive = moment ~= nil and moment.metadata.captureType == Enum.CaptureType.Video
	end

	local getItemHeight = React.useCallback(function(p: number): number
		setState(p)
		return p * 1.5 + 48
	end, {})

	local callback = React.useCallback(function()
		if onTileImpression == nil or state <= 0 then
			return
		end
		local current = ref.current
		local x = if current ~= nil then current.CanvasPosition.X else 0

		local visibleTileRange, limit = getVisibleTileRange(x, state, 12, numColumns, fractionalItemAmount, #moments)
		for i = visibleTileRange, limit do
			if not ref4.current[i] then
				ref4.current[i] = true
				onTileImpression(i)
			end
		end
	end, { onTileImpression, state, numColumns, fractionalItemAmount, #moments })

	React.useEffect(function()
		if ref5.current ~= moments then
			ref5.current = moments
			ref4.current = {}
		end

		callback()
	end, { moments, callback })

	local onChangeCanvasPosition = React.useCallback(function()
		local current = ref.current
		if current == nil or state <= 0 then
			return
		end
		if ref2.current ~= nil then
			task.cancel(ref2.current)
		end
		ref2.current = task.delay(0.2, function()
			ref2.current = nil
			local current = ref.current
			if current == nil then
				return
			end
			local v = state + 12
			local clamped = math.clamp(math.round(current.CanvasPosition.X / v) + 1, 1, #moments)
			setActiveIndex(clamped)

			callback()
		end)
	end, { state, #moments, callback })

	React.useEffect(function()
		return function()
			if ref2.current ~= nil then
				task.cancel(ref2.current)
				ref2.current = nil
			end
		end
	end, {})

	local renderItem = React.useCallback(function(moment, layoutOrder: number, itemSize: UDim2)
		return React.createElement(MomentTile, {
			moment = moment,
			layoutOrder = layoutOrder,
			itemSize = itemSize,
			isActive = navigationFocus and layoutOrder == activeIndex,
			onActivated = function()
				local current = ref3.current
				if current ~= nil then
					current.release()
				end
				props.onSelectMoment(layoutOrder)
			end,
		}), moment.momentId
	end, { navigationFocus, activeIndex, props.onSelectMoment })

	local carousel = React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, state * 1.5 + 48),
		[React.Change.AbsoluteSize] = v,
	}, {
		CollectionCarousel = React.createElement(CollectionCarousel, {
			LayoutOrder = 1,
			title = "Moments",
			items = moments,
			renderItem = renderItem,
			getItemHeight = getItemHeight,
			scrollingFrameRef = ref,
			onChangeCanvasPosition = onChangeCanvasPosition,
			numColumns = numColumns,
			fractionalItemAmount = fractionalItemAmount,
			columnGap = 12,
			sideMargin = sideMargin,
			onActivateHeader = props.onActivateHeader,
		}),
	})

	if navigationFocus and result then
		return React.createElement(MomentsCarouselMediaProvider, {
			moments = moments,
			activeIndex = activeIndex,
			playbackActive = playbackActive,
			mediaCornerRadius = tokens.Radius.Large,
			handoffRef = ref3,
		}, { Carousel = carousel })
	end

	return carousel
end

return MomentsCarousel