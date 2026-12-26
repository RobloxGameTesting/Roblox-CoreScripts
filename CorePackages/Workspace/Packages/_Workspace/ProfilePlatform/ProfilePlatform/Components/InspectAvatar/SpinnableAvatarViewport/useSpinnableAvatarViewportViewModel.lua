local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local EditProfileBackground = require(parent.EditProfileBackground)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Types = require(ProfilePlatform.Common.Types)
local InspectAvatarUtils = require(script.Parent.Parent.InspectAvatarUtils)
local ItemDisplayHelpers = require(script.Parent.Parent.ItemDisplayHelpers)
local AvatarSpin = script.Parent.Parent.AvatarSpin
local AvatarSpinPhysics = require(AvatarSpin.AvatarSpinPhysics)
local CalloutItemInfo = require(AvatarSpin.CalloutItemInfo)
local CalloutLayout = require(AvatarSpin.CalloutLayout)
local CalloutScoring = require(AvatarSpin.CalloutScoring)
local ItemAnchors = require(AvatarSpin.ItemAnchors)
local AnchorSurfaceSnap = require(AvatarSpin.AnchorSurfaceSnap)
local GetInspectAvatarSpinIntroStore = require(ProfilePlatform.Stores.GetInspectAvatarSpinIntroStore)
local TapTargets = require(AvatarSpin.TapTargets)
local SpinnableAvatarViewportView = require(script.Parent.SpinnableAvatarViewportView)
local useSpinDragInput = require(script.Parent.useSpinDragInput)
local useSpinRenderLoop = require(script.Parent.useSpinRenderLoop)
local Types2 = require(script.Parent.Types)

local useTokens = Foundation.Hooks.useTokens
local usePreferences = Foundation.Hooks.usePreferences
local isItemPurchasable = InspectAvatarUtils.isItemPurchasable
local getEffectivePrice = InspectAvatarUtils.getEffectivePrice
local getStatusKind = CalloutItemInfo.getStatusKind
local getCurrentPriceLine = CalloutItemInfo.getCurrentPriceLine

local function yawFacingCamera(normal: Vector3): number -- 1 equivalent call inferred from this helper
	return math.deg(math.atan2(normal.X, -normal.Z))
end

local priceStatusLocalizationKeys = {}
for k, priceStatusLocalizationKey in ItemDisplayHelpers.PRICE_STATUS_LOCALIZATION_KEYS do
	priceStatusLocalizationKeys[k] = priceStatusLocalizationKey
end

local function useSpinnableAvatarViewportViewModel(data)
	local serviceOverrides = data.serviceOverrides
	local runService
	if serviceOverrides and serviceOverrides.runService then
		runService = serviceOverrides.runService
	else
		runService = RunService
	end
	local userInputService
	if serviceOverrides and serviceOverrides.userInputService then
		userInputService = serviceOverrides.userInputService
	else
		userInputService = UserInputService
	end

	local clock = if serviceOverrides and serviceOverrides.clock then serviceOverrides.clock else os.clock
	local playSnapHaptic = if serviceOverrides then serviceOverrides.playSnapHaptic else nil
	local reducedMotion = usePreferences().reducedMotion == true
	local ref = React.useRef(reducedMotion)
	ref.current = reducedMotion

	local tokens = useTokens()
	local localization = useLocalization({
		buy = "Feature.Catalog.Action.Buy",
		rotate = "Feature.Avatar.Action.Rotate",
	})
	local localization2 = useLocalization(priceStatusLocalizationKeys)

	local scene, setScene = React.useState(nil)
	local showHint, setShowHint = React.useState(false)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(CFrame.new())
	local ref5 = React.useRef(nil)
	local focusedId, setFocusedId = React.useState(nil)
	local ref6 = React.useRef(nil)
	ref6.current = focusedId

	local displayItemsById = React.useMemo(function()
		local displayItemsById = {}
		for _, displayItem in data.displayItems do
			if displayItem.id then
				displayItemsById[displayItem.id] = displayItem
			end
		end
		return displayItemsById
	end, { data.displayItems })

	local result = React.useMemo(function()
		local result = {}
		for k, displayItem in data.displayItems do
			if displayItem.id then
				result[displayItem.id] = k
			end
		end
		return result
	end, { data.displayItems })

	local findAccessory = if serviceOverrides then serviceOverrides.findAccessory else nil
	local itemAnchors = React.useMemo(function()
		if not scene then
			return {}
		end
		local resolved = ItemAnchors.resolve(scene.character, data.displayItems, findAccessory)
		return AnchorSurfaceSnap.snap(
			scene.worldModel,
			resolved,
			scene.character:GetPivot(),
			scene.camera.CFrame.Position
		)
	end, { scene, data.displayItems, findAccessory })

	local rankingById = React.useMemo(function()
		local effectivePrices = {}
		for k, displayItem in displayItemsById do
			effectivePrices[k] = getEffectivePrice(displayItem)
		end
		local priceRanks = CalloutScoring.priceRanks(effectivePrices)
		local result = {}
		for k, displayItem in displayItemsById do
			result[k] = { statusKind = getStatusKind(displayItem), priceRank = priceRanks[k] }
		end
		return result
	end, { displayItemsById })

	local coverageById = React.useMemo(function()
		local viewCoveragesByItemId = {}
		for _, itemAnchor in itemAnchors do
			viewCoveragesByItemId[itemAnchor.itemId] = CalloutScoring.viewCoverage(itemAnchor.anchors)
		end
		return viewCoveragesByItemId
	end, { itemAnchors })

	local pinItemIds = React.useMemo(function()
		local itemIds = {}
		for _, itemAnchor in itemAnchors do
			table.insert(itemIds, itemAnchor.itemId)
		end
		return itemIds
	end, { itemAnchors })

	local isClosing = data.isClosing == true
	local ref7 = React.useRef(isClosing)
	ref7.current = isClosing

	local userId = data.userId
	local ref8 = React.useRef(userId)
	ref8.current = userId
	local ref9 = React.useRef(nil)

	local onSceneReady = React.useCallback(function(current)
		if ref8.current ~= userId or ref9.current == current then
			return
		end
		ref9.current = current
		ref4.current = current.character:GetPivot()
		local avatarSpinPhysics = AvatarSpinPhysics.new()

		if
			not ref.current
			and not ref7.current
			and not GetInspectAvatarSpinIntroStore(false).getHasPlayedIntro(false)
		then
			GetInspectAvatarSpinIntroStore(false).markIntroPlayed()
			avatarSpinPhysics:tweenBy(360, 2.4)
		end
		ref3.current = avatarSpinPhysics
		setScene(current)
	end, { userId })

	local scene2 = data.scene
	React.useEffect(function()
		if scene2 then
			onSceneReady(scene2)
		end
	end, { scene2, onSceneReady })

	React.useEffect(function()
		if not scene2 or scene ~= scene2 then
			return nil
		end
		local character = scene2.character
		local current = ref4.current
		return function()
			if character.Parent then
				character:PivotTo(current)
			end
		end
	end, { scene2, scene })

	React.useEffect(function()
		local current = ref3.current
		if not isClosing or not current then
			return
		end
		ref5.current = nil
		current:tweenBy(AvatarSpinPhysics.shortestDelta(current.angle, 0), 0.28)
	end, { isClosing })

	local onCalloutsShown = data.onCalloutsShown
	local onCalloutsRevealed = React.useCallback(function(items)
		if not onCalloutsShown then
			return
		end
		local displayItems = {}
		for _, item in items do
			local displayItem = displayItemsById[item.id]
			if displayItem then
				table.insert(displayItems, displayItem)
			end
		end
		onCalloutsShown(displayItems)
	end, { onCalloutsShown, displayItemsById })

	local spinRenderLoop = useSpinRenderLoop({
		scene = scene,
		physicsRef = ref3,
		baseCFrameRef = ref4,
		dragRef = ref5,
		wasThrownRef = ref2,
		isClosingRef = ref7,
		focusedId = focusedId,
		focusedIdRef = ref6,
		itemAnchors = itemAnchors,
		rankingById = rankingById,
		coverageById = coverageById,
		runService = runService,
		snapHapticOverride = playSnapHaptic,
		setShowHint = setShowHint,
		onCalloutsRevealed = onCalloutsRevealed,
	})
	local placements = spinRenderLoop.placements
	local pinStates = spinRenderLoop.pinStates
	local revealedRef = spinRenderLoop.revealedRef
	local placementsRef = spinRenderLoop.placementsRef

	local openItemDetails = data.openItemDetails
	local onBuyItem = data.onBuyItem

	local callback = React.useCallback(function(key: string, p)
		local displayItem = displayItemsById[key]
		if not displayItem then
			return
		end
		setFocusedId(key)
		local itemType = displayItem.itemType or "Asset"
		if p then
			openItemDetails(key, itemType, result[key], p)
		else
			openItemDetails(key, itemType, result[key])
		end
	end, { displayItemsById, result, openItemDetails })

	local onPinActivated = React.useCallback(function(p: string)
		callback(p, "pin")
	end, { callback })

	local onTap = React.useCallback(function(p)
		local layer = p.layer
		if not scene or not layer then
			setFocusedId(nil)
			return
		end
		local offset = p.startPosition - layer.AbsolutePosition
		local current = if revealedRef.current then placementsRef.current else {}
		if TapTargets.isOverPinOrCard(offset, current, pinStates:getValue()) then
			return
		end
		local tappedItem = TapTargets.findTappedItem(scene, itemAnchors, offset, pinStates:getValue())
		if tappedItem and displayItemsById[tappedItem] then
			callback(tappedItem)
		else
			setFocusedId(nil)
		end
	end, { scene, itemAnchors, displayItemsById, callback, pinStates })

	local spinDragInput = useSpinDragInput({
		physicsRef = ref3,
		dragRef = ref5,
		wasThrownRef = ref2,
		isClosing = isClosing,
		userInputService = userInputService,
		clock = clock,
		setFocusedId = setFocusedId,
		setShowHint = setShowHint,
		onTap = onTap,
		onSpinStarted = data.onSpinStarted,
	})

	local focusItem = React.useCallback(function(p: string): boolean
		local current = ref3.current
		local foundItemAnchor
		for _, itemAnchor in itemAnchors do
			if itemAnchor.itemId == p then
				foundItemAnchor = itemAnchor
				break
			end
		end
		if not foundItemAnchor or not current or ref6.current == p then
			return false
		end
		setFocusedId(p)

		local angle = current.angle
		local foundShortestDelta
		for _, anchor in foundItemAnchor.anchors do
			if anchor.normal and anchor.weight >= 0.85 then
				local shortestDelta = AvatarSpinPhysics.shortestDelta(angle, yawFacingCamera(anchor.normal)) -- inferred equivalent call
				if foundShortestDelta == nil or math.abs(shortestDelta) < math.abs(foundShortestDelta) then
					foundShortestDelta = shortestDelta
				end
			end
		end
		if foundShortestDelta and math.abs(foundShortestDelta) > AvatarSpinPhysics.SNAP_TOLERANCE_DEGREES then
			local v = if ref.current then 0.001 else math.abs(foundShortestDelta) / 360 * 0.7 + 0.3
			current:tweenBy(foundShortestDelta, v)
		end
		return true
	end, { itemAnchors })

	local controllerRef = data.controllerRef
	React.useEffect(function()
		if not controllerRef then
			return nil
		end
		controllerRef.current = { focusItem = focusItem }
		return function()
			controllerRef.current = nil
		end
	end, { controllerRef, focusItem })

	local callouts = React.useMemo(
		function()
			local result = {}
			if isClosing then
				return result
			end
			for _, placement in placements do
				local displayItem = displayItemsById[placement.id]
				if not displayItem then
					continue
				end
				local id = placement.id
				table.insert(result, {
					id = id,
					name = displayItem.name or "",
					priceLineContent = getCurrentPriceLine(displayItem, tokens, localization2),
					buyText = if isItemPurchasable(displayItem) then localization.buy else nil,
					onBuy = function()
						onBuyItem(id)
					end,
					onActivated = function()
						callback(id, "callout")
					end,
					isFocused = id == focusedId,
					position = Vector2.new(placement.x, placement.y),
					size = Vector2.new(placement.width, placement.height),
					attachPoint = Vector2.new(placement.attachX, placement.attachY),
				})
			end
			return result
		end,
		{
			placements,
			isClosing,
			focusedId,
			displayItemsById,
			tokens,
			localization2,
			localization,
			onBuyItem,
			callback,
		}
	)

	return {
		showScene = scene2 == nil,
		height = data.height,
		userId = data.userId,
		userThumbnail = data.userThumbnail,
		onSceneReady = onSceneReady,
		onInputBegan = spinDragInput.onInputBegan,
		pinItemIds = pinItemIds,
		pinStates = pinStates,
		pinColor = tokens.Color.Extended.White.White_100.Color3,
		pinRingColor = tokens.Color.OverMedia.OverMedia_0.Color3,
		focusColor = tokens.Color.ActionEmphasis.Background.Color3,
		onPinActivated = onPinActivated,
		callouts = callouts,
		areCalloutsShown = spinRenderLoop.areCalloutsShown and not isClosing,
		reduceMotion = reducedMotion,
		showHint = showHint and not isClosing,
		hintText = localization.rotate,
	}
end

return useSpinnableAvatarViewportViewModel