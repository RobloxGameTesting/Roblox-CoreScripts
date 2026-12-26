local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local AvatarExperienceSave = require(parent.AvatarExperienceSave)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local SignalsReact = require(parent.SignalsReact)
local Navigation = require(parent.Navigation)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local Foundation = require(parent.Foundation)
local ToastRodux = require(parent.ToastRodux)
local tutils = require(parent.tutils)

local IconName = Foundation.Enums.IconName

local FFlagAXExtendUndoRedoTracking = AvatarExperienceFlags.FFlagAXExtendUndoRedoTracking

local FFlagAXMigrateBuilderIcons = AvatarExperienceFlags.FFlagAXMigrateBuilderIcons
local FFlagAXResetAvatarButton = AvatarExperienceFlags.FFlagAXResetAvatarButton

local SlotBasedEditorAnalytics = AvatarExperienceAnalytics.Surfaces.SlotBasedEditorAnalytics

local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage
local ToastType = ToastRodux.Enums.ToastType

local useSelectorSignal = AvatarExperienceCommon.Hooks.useSelectorSignal
local useTokens = Foundation.Hooks.useTokens

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useAvatarSaveContext = AvatarExperienceSave.Context.useAvatarSaveContext
local useNavigation = Navigation.useNavigation
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen

local CharacterHistoryStateChangeButtonActivated = AvatarExperienceCommon.State.Actions.CharacterHistoryStateChangeButtonActivated
local ClearScreens = AvatarExperienceNavigation.Actions.ClearScreens

local MenuItemEnum = require(AvatarExperienceControlBar.Enums.MenuItemEnum)

local selectCharacterData = if FFlagAXResetAvatarButton then AvatarExperienceSave.Selectors.selectCharacterData else nil
local clearTryOns = require(parent.AvatarExperienceRodux).Actions.ClearTryOns

local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)
local Constants = require(AvatarExperienceControlBar.Constants)

local currentToastMessage = if FFlagAXResetAvatarButton
	then {
		toastMessage = "Feature.Avatar.Message.OutfitCleared",
		isLocalized = false,
		toastType = ToastType.SuccessConfirmation,
	}
	else nil

local function useUndoRedoBarViewModel()
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local tokens = if FFlagAXMigrateBuilderIcons then useTokens() else nil
	local avatarSaveContext = useAvatarSaveContext()
	local getHistorySignal = avatarSaveContext.getHistorySignal
	local getCurrentHistoryIndexSignal = avatarSaveContext.getCurrentHistoryIndexSignal

	local selectorSignal = if FFlagAXResetAvatarButton
		then useSelectorSignal(selectCharacterData, tutils.deepEqual)
		else nil

	local avatarRoute = if FFlagAXExtendUndoRedoTracking then useAvatarRoute() else nil
	local signalState = SignalsReact.useSignalState(getHistorySignal)
	local signalState2 = SignalsReact.useSignalState(getCurrentHistoryIndexSignal)

	local signalState3 = if FFlagAXResetAvatarButton
		then SignalsReact.useSignalState(selectorSignal)
		else nil

	local disabled = React.useMemo(function(): boolean
		if signalState2 and signalState then
			return signalState2 == 1
		end
		return true
	end, { signalState2, signalState })

	local disabled2 = React.useMemo(function(): boolean
		if signalState2 and signalState then
			return signalState2 == #signalState
		end
		return true
	end, { signalState2, signalState })

	local disabled3 = if FFlagAXResetAvatarButton
		then React.useMemo(function(): boolean
			if
				signalState3
				and signalState3.tryOn
				and signalState3.tryOn.OutfitTryOn
				and next(signalState3.tryOn.OutfitTryOn.TryOnItems) ~= nil
			then
				return false
			end

			if not signalState3 or not signalState3.equipped or not signalState3.equipped.EquippedAssets then
				return true
			end

			for k in signalState3.equipped.EquippedAssets do
				if table.find(Constants.AssetTypeStringsToKeep, k) == nil then
					return false
				end
			end

			return true
		end, { signalState3, signalState })
		else nil

	local callback = React.useCallback(function(isUndo: boolean)
		if avatarSaveContext then
			local result = avatarSaveContext.updateHistoryIndexAndGetCharacterData(
				signalState2 + (isUndo and -1 or 1)
			)
			if result then
				SlotBasedEditorAnalytics.trackUndoRedoClick(
					isUndo,
					if FFlagAXExtendUndoRedoTracking and avatarRoute and avatarRoute.opaque then avatarRoute.opaque.name else nil
				)

				dispatch(CharacterHistoryStateChangeButtonActivated({
					isUndo = isUndo,
					equipped = result.equipped,
					tryOn = result.tryOn,
				}))

				navigation.dispatch(ClearScreens({ AvatarScreen.LookDetails }))
			end
		end
	end, { dispatch, avatarSaveContext, signalState2, navigation, avatarRoute, signalState })

	local fn = if FFlagAXResetAvatarButton
		then React.useCallback(function()
			local result = selectorSignal(false)

			if result then
				if SlotBasedEditorAnalytics.trackAvatarRemoveAllClick and avatarRoute and avatarRoute.opaque then
					SlotBasedEditorAnalytics.trackAvatarRemoveAllClick(avatarRoute.opaque.name)
				end

				local equippedAssets = {}

				for _, key in Constants.AssetTypeStringsToKeep do
					equippedAssets[key] = result.equipped.EquippedAssets[key]
				end

				result.equipped.EquippedAssets = equippedAssets

				dispatch(CharacterHistoryStateChangeButtonActivated(result))

				dispatch(clearTryOns())

				dispatch(SetCurrentToastMessage(currentToastMessage))
			end
		end, { dispatch })
		else nil

	if FFlagAXExtendUndoRedoTracking then
		React.useEffect(function()
			if
				SlotBasedEditorAnalytics.trackUndoHistoryCount
				and avatarRoute
				and avatarRoute.opaque
				and signalState
				and #signalState
			then
				SlotBasedEditorAnalytics.trackUndoHistoryCount(avatarRoute.opaque.name, #signalState)
			end
		end, { signalState, avatarRoute })
	end

	local items = React.useMemo(
		function()
			local v

			if FFlagAXResetAvatarButton then
				v = {
					{
						type = "icon",
						id = MenuItemEnum.Reset.Reset,
						icon = IconName.ArrowSpinClockwise,
						iconSize = tokens.Size.Size_500,
						isActive = false,
						onActivated = function()
							fn()
						end,
						disabled = disabled3,
					},
					{
						type = "icon",
						id = MenuItemEnum.Undo,
						icon =
							if FFlagAXMigrateBuilderIcons then IconName.ArrowCurlToLeft else "icons/actions/edit/undo",

						onActivated = function()
							callback(true)
						end,
						disabled = disabled,
						isActive = false,
					},
					{
						type = "icon",
						id = MenuItemEnum.Redo,
						icon =
							if FFlagAXMigrateBuilderIcons then IconName.ArrowCurlToRight else "icons/actions/edit/redo",

						onActivated = function()
							callback(false)
						end,
						disabled = disabled2,
						isActive = false,
					},
				}
			else
				v = {
					{
						type = "icon",
						id = MenuItemEnum.Undo,
						icon =
							if FFlagAXMigrateBuilderIcons then IconName.ArrowCurlToLeft else "icons/actions/edit/undo",

						onActivated = function()
							callback(true)
						end,
						disabled = disabled,
						isActive = false,
					},
					{
						type = "icon",
						id = MenuItemEnum.Redo,
						icon =
							if FFlagAXMigrateBuilderIcons then IconName.ArrowCurlToRight else "icons/actions/edit/redo",

						onActivated = function()
							callback(false)
						end,
						disabled = disabled2,
						isActive = false,
					},
				}
			end

			return v
		end,
		if FFlagAXResetAvatarButton then {
			disabled,
			disabled2,
			disabled3,
			callback,
			fn,
		} else {
			disabled,
			disabled2,
			callback,
		}
	)

	return { items = items }
end

return useUndoRedoBarViewModel