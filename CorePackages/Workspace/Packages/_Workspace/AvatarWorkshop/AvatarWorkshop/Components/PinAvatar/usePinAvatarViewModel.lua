local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Localization = require(parent.Localization)
local DataHydration = require(parent.DataHydration)
local GameGetGameInfoStore = require(parent.DataHydration.GameGetGameInfoStore)

local FFlagAXAvatarWorkshopDecodeStringOutfitId = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopDecodeStringOutfitId)
local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)
local usePinnedOutfitId = require(AvatarWorkshop.Hooks.usePinnedOutfitId)
local useCanUseCustomOutfitNames = require(AvatarWorkshop.Hooks.useCanUseCustomOutfitNames)
local useShowToast = require(AvatarWorkshop.Hooks.useShowToast)
local useStartSaveAvatarFlow = require(AvatarWorkshop.Hooks.useStartSaveAvatarFlow)
local useWornOutfit = require(AvatarWorkshop.Hooks.useWornOutfit)
local PinnedOutfitGetPinnedOutfitStore = require(parent.DataHydration.PinnedOutfitGetPinnedOutfitStore)
local getWornOutfitStore = require(AvatarWorkshop.Stores.Getters.getWornOutfitStore)
local escapeRichText = require(AvatarWorkshop.Utils.escapeRichText)
local getUniverseId = require(AvatarWorkshop.Utils.getUniverseId)
local PinAvatarView = require(script.Parent.PinAvatarView)

local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState
local DataStatus = DataHydration.DataStatus

local signal, fn = Signals.createSignal(0)
local count = 0

local computed = Signals.createComputed(function()
	return nil
end)

local function outfitIdToString(p: number): string -- 1 equivalent call inferred from this helper
	return string.format("%.0f", p)
end

local function useGameName(universeId: string?)
	local fetchGameInfo = if universeId then GameGetGameInfoStore(false).getAndFetchGameInfo(universeId) else nil
	local signalState = useSignalState(if fetchGameInfo then fetchGameInfo.data else computed)
	local signalState2 = useSignalState(if fetchGameInfo then fetchGameInfo.status else computed)
	return if signalState then signalState.name else nil, signalState2 == DataStatus.NotReady
end

local function usePinAvatarViewModel()
	local universeId = getUniverseId()
	local signalState = useSignalState(PinnedOutfitGetPinnedOutfitStore)
	local pinnedOutfitId, v = usePinnedOutfitId(universeId)

	local wornOutfit = useWornOutfit(if FFlagAXAvatarWorkshopPinning then pinnedOutfitId else nil)
	local itemId = if wornOutfit then tostring(wornOutfit.itemId) else nil
	local signalState2 = useSignalState(getWornOutfitStore)
	local signalState3 = useSignalState(signalState2.getIsSearchComplete)
	local startSaveAvatarFlow = useStartSaveAvatarFlow()
	local gameName, v2 = useGameName(universeId)

	local canUseCustomOutfitNames = useCanUseCustomOutfitNames()
	local avatar = useLocalization({ avatar = "CommonUI.Features.Label.Avatar" }).avatar
	local avatarName = if wornOutfit and canUseCustomOutfitNames then wornOutfit.itemName else avatar

	local isNotReady = v == DataStatus.NotReady

	local gameName2 = gameName or ""

	local localization = useLocalization({
		confirmTitle = {
			"Feature.AvatarWorkshop.Heading.PinAvatarToGame",
			gameName = gameName2,
		},

		confirmBody = {
			"Feature.AvatarWorkshop.Description.PinAvatarToGame",
			gameName = escapeRichText(gameName2),
		},
		confirmText = "CommonUI.Controls.Action.OK",
		cancelText = "CommonUI.Controls.Action.Cancel",
		pinnedText = {
			"Feature.AvatarWorkshop.Message.AvatarPinned",
			avatarName = avatarName,
			gameName = gameName2,
		},
		unpinnedText = {
			"Feature.AvatarWorkshop.Message.AvatarUnpinned",
			avatarName = avatarName,
			gameName = gameName2,
		},
		pinErrorText = "Feature.AvatarWorkshop.Message.PinAvatarError",
		unpinErrorText = "Feature.AvatarWorkshop.Message.UnpinAvatarError",
	})

	local isConfirmOpen, setIsConfirmOpen = React.useState(false)
	local isAddFirstOpen, setIsAddFirstOpen = React.useState(false)
	local isPinDisabled = useSignalState(signal) > 0
	local showToast = useShowToast()

	local ref = React.useRef(true)

	React.useEffect(function()
		ref.current = true
		return function()
			ref.current = false
		end
	end, {})

	React.useEffect(function()
		if universeId == nil or itemId ~= nil then
			return function() end
		end
		return signalState2.fetchRemainingPages()
	end, { universeId, signalState2, itemId == nil, signalState3 })

	local callback = React.useCallback(function(title: string)
		if title == "" then
			return
		end
		showToast({ title = title, testId = "avatar-workshop-pin-avatar-toast" })
	end, { showToast })

	local callback2 = React.useCallback(function(callback2, p: string, p2: string)
		fn(signal() + 1)
		if FFlagAXAvatarWorkshopPinning then
			count += 1
		end
		callback2()
			:andThen(function()
				if ref.current then
					callback(p)
				end
			end, function()
				if ref.current then
					callback(p2)
				end
			end)
			:finally(function()
				fn(signal() - 1)
			end)
	end, { callback })

	local isPinned = itemId ~= nil and itemId == pinnedOutfitId

	local onPinActivated = React.useCallback(
		function()
			if not universeId then
				return
			end

			if not itemId then
				if gameName == nil then
					callback(localization.pinErrorText)
				else
					setIsAddFirstOpen(true)
				end
				return
			end

			if isPinned then
				callback2(function()
					return signalState.unpinOutfit(universeId, itemId)
				end, if gameName ~= nil then localization.unpinnedText else "", localization.unpinErrorText)
			elseif gameName == nil then
				callback(localization.pinErrorText)
			else
				setIsConfirmOpen(true)
			end
		end,
		{
			universeId,
			itemId,
			isPinned,
			gameName,
			signalState,
			callback2,
			callback,
			localization.unpinnedText,
			localization.pinErrorText,
			localization.unpinErrorText,
		}
	)

	local onConfirm = React.useCallback(
		function()
			setIsConfirmOpen(false)
			if not universeId or not itemId then
				return
			end

			callback2(function()
				return signalState.pinOutfit(universeId, itemId)
			end, localization.pinnedText, localization.pinErrorText)
		end,
		{
			universeId,
			itemId,
			signalState,
			callback2,
			localization.pinnedText,
			localization.pinErrorText,
		}
	)

	local onCancel = React.useCallback(function()
		setIsConfirmOpen(false)
	end, {})

	local onAddFirstConfirm = React.useCallback(
		function()
			setIsAddFirstOpen(false)
			local thisCount = count
			startSaveAvatarFlow({
				onSaved = function(p: number?)
					if FFlagAXAvatarWorkshopPinning and count ~= thisCount then
						return
					end
					if p == nil or universeId == nil then
						if ref.current then
							callback(localization.pinErrorText)
						end
						return
					end
					callback2(function()
						return signalState.pinOutfit(
							universeId,
							if FFlagAXAvatarWorkshopDecodeStringOutfitId then outfitIdToString(p) else tostring(p) -- inferred equivalent call
						)
					end, localization.pinnedText, localization.pinErrorText)
				end,
			})
		end,
		{
			universeId,
			startSaveAvatarFlow,
			signalState,
			callback2,
			callback,
			localization.pinnedText,
			localization.pinErrorText,
		}
	)

	local onAddFirstCancel = React.useCallback(function()
		setIsAddFirstOpen(false)
	end, {})

	return {
		isPinVisible = universeId ~= nil,
		isPinned = isPinned,
		isPinDisabled = isPinDisabled
			or itemId ~= nil and isNotReady
			or itemId == nil and not signalState3
			or gameName == nil and v2,
		onPinActivated = onPinActivated,
		isConfirmOpen = isConfirmOpen,
		confirmTitle = localization.confirmTitle,
		confirmBody = localization.confirmBody,
		confirmText = localization.confirmText,
		cancelText = localization.cancelText,
		onConfirm = onConfirm,
		onCancel = onCancel,
		isAddFirstOpen = isAddFirstOpen,
		addFirstGameName = gameName2,
		onAddFirstConfirm = onAddFirstConfirm,
		onAddFirstCancel = onAddFirstCancel,
	}
end

return usePinAvatarViewModel