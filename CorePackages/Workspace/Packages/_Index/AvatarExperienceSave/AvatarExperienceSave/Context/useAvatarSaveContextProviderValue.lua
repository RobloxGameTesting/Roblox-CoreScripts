local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")

local parent = AvatarExperienceSave.Parent

local React = require(parent.React)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local Dash = require(parent.Dash)
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local ToastRodux = require(parent.ToastRodux)
local tutils = require(parent.tutils)
local Navigation = require(parent.Navigation)
local RoactNavigation = require(parent.RoactNavigation)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local NavigationRodux = require(parent.NavigationRodux)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)
local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout

local useHydrateEquippedAvatarOutfitId = AvatarExperienceCommon.Hooks.useHydrateEquippedAvatarOutfitId
local useSelectorSignal = AvatarExperienceCommon.Hooks.useSelectorSignal
local useSignal = AvatarExperienceCommon.Hooks.useSignal
local useComputedSignal = AvatarExperienceCommon.Hooks.useComputedSignal
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore
local useNavigation = Navigation.useNavigation

local AvatarSaveContext = require(script.Parent.AvatarSaveContext)
local SaveStatusEnum = require(AvatarExperienceSave.Enums.SaveStatusEnum)
local ToastType = ToastRodux.Enums.ToastType
local Actions = RoactNavigation.Actions
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen
local AppPage = RobloxAppEnums.AppPage
local CustomGetStateForAction = AvatarExperienceNavigation.Enums.CustomGetStateForAction

local saveAvatar = require(AvatarExperienceSave.Requests.saveAvatar)
local saveProfileConfiguration = require(AvatarExperienceSave.Requests.saveProfileConfiguration)

local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage

local CharacterHistoryStateChangeButtonActivated = AvatarExperienceCommon.State.Actions.CharacterHistoryStateChangeButtonActivated
local RegisterCustomGetStateForAction = AvatarExperienceNavigation.Actions.RegisterCustomGetStateForAction

local shouldInsertNewHistoryEntry = require(AvatarExperienceSave.Utils.shouldInsertNewHistoryEntry)
local shouldReplaceLastHistoryEntry = require(AvatarExperienceSave.Utils.shouldReplaceLastHistoryEntry)
local getSaveDict = require(AvatarExperienceSave.Utils.getSaveDict)
local checkHasChangesToSave = require(AvatarExperienceSave.Utils.checkHasChangesToSave)
local getInvalidAssetIdsToAssetTypeIdMap = require(AvatarExperienceSave.Utils.getInvalidAssetIdsToAssetTypeIdMap)
local removeInvalidAssetsFromCharacterData = require(AvatarExperienceSave.Utils.removeInvalidAssetsFromCharacterData)
local checkCharacterDataHasTryOnItems = require(AvatarExperienceSave.Utils.checkCharacterDataHasTryOnItems)
local selectCharacterData = require(AvatarExperienceSave.Selectors.selectCharacterData)
local selectHasAvatarData = require(AvatarExperienceSave.Selectors.selectHasAvatarData)
local NavigateToRoute = NavigationRodux.Thunks.NavigateToRoute
local SharedFlags = require(parent.SharedFlags)
local FFlagSplitPaneAvatarInitialSnapshot = SharedFlags.FFlagSplitPaneAvatarInitialSnapshot
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local buildHumanoidDescription = AvatarExperienceCommon.Utils.buildHumanoidDescription
local getGearAssetIdFromEquippedAssets = AvatarExperienceCommon.Utils.getGearAssetIdFromEquippedAssets

local getAssetIdToAssetTypeIdFromHumanoidDescription = AvatarExperienceCommon.Utils.getAssetIdToAssetTypeIdFromHumanoidDescription

local defineFastInt = game:DefineFastInt("FIntAXMinSaveIntervalSeconds", 2)
local defineFastInt2 = game:DefineFastInt("AXMaxUndoRedoHistory", 20)
local FFlagAXEnableManualSavingBlockingPrompt = AvatarExperienceFlags.FFlagAXEnableManualSavingBlockingPrompt
local FFlagAXBackgroundsPersistence = AvatarExperienceFlags.FFlagAXBackgroundsPersistence
local FFlagAXTimeoutAcknowledgementGating = AvatarExperienceFlags.FFlagAXTimeoutAcknowledgementGating
local FFlagAXMomentsLookTryOnDelayAutoSave = AvatarExperienceFlags.FFlagAXMomentsLookTryOnDelayAutoSave

local currentToastMessage = {
	toastMessage = "Feature.Avatar.Message.SaveThrottled",
	isLocalized = false,
	toastType = ToastType.InformationMessage,
}
local currentToastMessage2 = {
	toastMessage = "Feature.Avatar.Message.SaveSuccessWithInvalidAssets",
	isLocalized = false,
	toastType = ToastType.SuccessConfirmation,
}
local currentToastMessage3 = {
	toastMessage = "Feature.Avatar.Message.SaveSuccess",
	isLocalized = false,
	toastType = ToastType.SuccessConfirmation,
}
local currentToastMessage4 = {
	toastMessage = "Feature.Avatar.Message.SaveFailure",
	isLocalized = false,
	toastType = ToastType.InformationMessage,
}

local byRouteName = {
	Home = AppPage.Home,
	More = AppPage.More,
	Chat = AppPage.Chat,
	Games = AppPage.Games,
}

local function buildHumanoidDescriptionForCharacterData(humanoid) -- 1 equivalent call inferred from this helper
	return buildHumanoidDescription({
		currentAssets = humanoid.equipped.EquippedAssets,
		avatarScales = humanoid.equipped.AvatarScales,
		bodyColor3s = humanoid.equipped.BodyColor3s,
		emotesSlotInfo = humanoid.equipped.EquippedEmotes.slotInfo,
	})
end

local function useAvatarSaveContextProviderValue()
	if FFlagSplitPaneAvatarInitialSnapshot then
		useHydrateEquippedAvatarOutfitId()
	end
	local dispatch = useDispatch()
	local navigation = useNavigation()

	local selectorSignal = useSelectorSignal(selectCharacterData, tutils.deepEqual)
	local selectorSignal2 = useSelectorSignal(selectHasAvatarData)

	local getHistorySignal, fn = useSignal({})
	local getCurrentHistoryIndexSignal, fn2 = useSignal(0)

	local getLastSuccessfullySavedStateSignal, fn3 = useSignal(nil)

	local signal, fn4 = useSignal(nil)
	local signal2, fn5 = useSignal(0)
	local signal3, fn6 = useSignal(false)
	local signal4
	local fn7
	if FFlagAXMomentsLookTryOnDelayAutoSave then
		signal4, fn7 = useSignal(nil)
	end

	local equippedAvatarOutfitIdStore
	local callback
	local callback2
	if FFlagSplitPaneAvatarInitialSnapshot then
		local store = useStore()
		local appearanceSnapshotStore = AvatarExperienceCommon.Stores.getAppearanceSnapshotStore(false)
		equippedAvatarOutfitIdStore = AvatarExperienceCommon.Stores.getEquippedAvatarOutfitIdStore(false)
		local getLastEquippedAvatarOutfitId = equippedAvatarOutfitIdStore.getLastEquippedAvatarOutfitId

		React.useEffect(
			function()
				return Signals.createEffect(function(p)
					local lastEquippedAvatarOutfitId = getLastEquippedAvatarOutfitId(p)
					local historySignal = getHistorySignal(false)
					local currentHistoryIndexSignal = getCurrentHistoryIndexSignal(false)
					local entry = historySignal[currentHistoryIndexSignal]
					if lastEquippedAvatarOutfitId ~= nil and entry and entry.lastEquippedOutfitId == nil then
						local characterData = selectCharacterData(store:getState())
						if tutils.deepEqual(entry.equipped, characterData.equipped) then
							local clone = table.clone(historySignal)
							local clone2 = table.clone(entry)
							clone2.lastEquippedOutfitId = lastEquippedAvatarOutfitId
							clone[currentHistoryIndexSignal] = clone2
							fn(clone)
						end
					end
				end)
			end,
			{ getLastEquippedAvatarOutfitId, getHistorySignal, getCurrentHistoryIndexSignal, store, fn }
		)

		callback = React.useCallback(function(): boolean
			local lastEquippedAvatarOutfitId = getLastEquippedAvatarOutfitId(false)
			local state = store:getState()
			if lastEquippedAvatarOutfitId == nil or not state.AvatarExperience.AvatarEditor.HasAvatarData then
				return false
			end
			local characterData = selectCharacterData(state)
			appearanceSnapshotStore.captureSnapshot({
				equipped = characterData.equipped,
				tryOn = { TryOn = {}, OutfitTryOn = { TryOnItems = {} }, LastSavedTriedOnOutfit = {} },
				lastEquippedOutfitId = lastEquippedAvatarOutfitId,
			})
			return true
		end, { getLastEquippedAvatarOutfitId, store, appearanceSnapshotStore })

		callback2 = React.useCallback(function(): boolean
			local snapshot = appearanceSnapshotStore.getSnapshot(false)
			if snapshot == nil then
				return false
			end
			local copy = tutils.deepCopy(snapshot)
			equippedAvatarOutfitIdStore.setLastEquippedAvatarOutfitId(copy.lastEquippedOutfitId)
			store:dispatch(CharacterHistoryStateChangeButtonActivated(copy))
			return true
		end, { appearanceSnapshotStore, equippedAvatarOutfitIdStore, store })
	else
		equippedAvatarOutfitIdStore = nil
	end

	React.useEffect(function()
		return Signals.createEffect(function(p)
			local result = selectorSignal2(p)
			local result2 = selectorSignal(p)
			local historySignal = getHistorySignal(false)

			local v = result2.equipped.BodyPartRangeIds and tutils.fieldCount(result2.equipped.BodyPartRangeIds) > 0
			if result and v and #historySignal == 0 then
				fn({ result2 })
				fn2(1)

				fn3(result2)
				fn4(nil)
				fn5(0)
			end
		end)
	end, {})

	React.useEffect(function()
		return Signals.createEffect(function(p)
			local result = selectorSignal(p)
			local historySignal = getHistorySignal(false)
			local currentHistoryIndexSignal = getCurrentHistoryIndexSignal(false)
			local v = historySignal[currentHistoryIndexSignal] or result
			if shouldInsertNewHistoryEntry(v, result) and #historySignal > 0 then
				local list = Dash.slice(historySignal, 1, currentHistoryIndexSignal)
				table.insert(list, result)
				local v2 = currentHistoryIndexSignal + 1

				if #list > defineFastInt2 then
					table.remove(list, 1)
					v2 -= 1
				end
				fn(list)
				fn2(v2)
			elseif shouldReplaceLastHistoryEntry(v, result) and #historySignal > 0 then
				local slice = Dash.slice(historySignal)
				slice[currentHistoryIndexSignal] = result
				fn(slice)
				fn2(currentHistoryIndexSignal)
			end
		end)
	end, {})

	local updateHistoryIndexAndGetCharacterData = React.useCallback(
		function(key: number)
			local historySignal = getHistorySignal(false)

			if key < 1 or key > #historySignal then
				return nil
			end
			if FFlagSplitPaneAvatarInitialSnapshot then
				local lastEquippedOutfitId = historySignal[key].lastEquippedOutfitId
				equippedAvatarOutfitIdStore.setLastEquippedAvatarOutfitId(lastEquippedOutfitId or "")
			end
			fn2(key)
			return historySignal[key]
		end,
		{
			getHistorySignal,
			fn2,
			if FFlagSplitPaneAvatarInitialSnapshot then equippedAvatarOutfitIdStore else nil,
		}
	)

	local callback3 = React.useCallback(
		function(p)
			local historySignal = getHistorySignal(false)
			local currentHistoryIndexSignal = getCurrentHistoryIndexSignal(false)
			local entry = historySignal[currentHistoryIndexSignal]
			if not entry then
				return nil
			end

			local v, v2 = removeInvalidAssetsFromCharacterData(entry, p)
			if v2 then
				historySignal[currentHistoryIndexSignal] = v
				fn(historySignal)
				return v
			end
			return nil
		end,
		{ getHistorySignal, fn, fn2 }
	)

	local getTimeoutStatusStore = AvatarExperienceCommon.Stores.getTimeoutStatusStore
	local timeoutStatusStore = getTimeoutStatusStore()

	local getSaveEligibilityStatusSignal = useComputedSignal(function(p)
		if timeoutStatusStore and timeoutStatusStore.getIsTimedOut(p) then
			return SaveStatusEnum.TimedOut
		end

		local historySignal = getHistorySignal(p)
		local currentHistoryIndexSignal = getCurrentHistoryIndexSignal(p)
		local lastSuccessfullySavedStateSignal = getLastSuccessfullySavedStateSignal(p)
		local result = signal(p)
		local entry = historySignal[currentHistoryIndexSignal]
		if not entry or not lastSuccessfullySavedStateSignal then
			return SaveStatusEnum.NoData
		end
		if result then
			return SaveStatusEnum.Saving
		end
		if lastSuccessfullySavedStateSignal and not checkHasChangesToSave(entry, lastSuccessfullySavedStateSignal) then
			return SaveStatusEnum.AlreadySaved
		end
		if checkCharacterDataHasTryOnItems(entry) then
			return SaveStatusEnum.HasTryOns
		end
		return SaveStatusEnum.Eligible
	end)

	local callback4 = React.useCallback(
		function(p, p2, p3, _, p4)
			local v = p3
			local v2 = SaveStatusEnum.Success

			local result

			if p4.Assets then
				local invalidAssetIdsToAssetTypeIdMap = getInvalidAssetIdsToAssetTypeIdMap(
					getAssetIdToAssetTypeIdFromHumanoidDescription(p),
					getAssetIdToAssetTypeIdFromHumanoidDescription(p2)
				)

				result = callback3(invalidAssetIdsToAssetTypeIdMap)

				v = removeInvalidAssetsFromCharacterData(v, invalidAssetIdsToAssetTypeIdMap)
			end

			fn3(v)
			fn4(nil)

			if result ~= nil then
				v2 = SaveStatusEnum.SuccessWithInvalidAssets
			end

			if v2 == SaveStatusEnum.Success then
				dispatch(SetCurrentToastMessage(currentToastMessage3))
			elseif v2 == SaveStatusEnum.SuccessWithInvalidAssets then
				dispatch(SetCurrentToastMessage(currentToastMessage2))
			end

			if result then
				dispatch(CharacterHistoryStateChangeButtonActivated(result))
			end

			return v2
		end,
		{
			getHistorySignal,
			getCurrentHistoryIndexSignal,
			fn3,
			fn4,
			callback3,
		}
	)

	local callback5 = React.useCallback(function(p)
		fn4(nil)
		if p == SaveStatusEnum.Throttled then
			dispatch(SetCurrentToastMessage(currentToastMessage))
		else
			dispatch(SetCurrentToastMessage(currentToastMessage4))
		end
	end, { fn4, dispatch })

	local trySaveAvatar = React.useCallback(
		function()
			return Promise.new(function(resolve, reject)
				if timeoutStatusStore and timeoutStatusStore.getIsTimedOut(false) then
					if
						FFlagAXTimeoutAcknowledgementGating
						and timeoutStatusStore.getStatus(false).requiresAcknowledgement
					then
						AvatarExperienceCommon.Utils.showAvatarChangeFeatureRestriction()
						return
					end
					callback5(SaveStatusEnum.TimedOut)
					return
				end

				local historySignal = getHistorySignal(false)
				local currentHistoryIndexSignal = getCurrentHistoryIndexSignal(false)
				local lastSuccessfullySavedStateSignal = getLastSuccessfullySavedStateSignal(false)
				local entry = historySignal[currentHistoryIndexSignal]

				if entry and lastSuccessfullySavedStateSignal then
					local result = signal2(false)
					if result > 0 and os.time() - result < defineFastInt then
						callback5(SaveStatusEnum.Throttled)
						return
					end

					fn4(entry)
					fn5(os.time())
					local humanoidDescriptionForCharacterData = buildHumanoidDescriptionForCharacterData(entry) -- inferred equivalent call
					local entry2 = Enum.HumanoidRigType[entry.equipped.AvatarType]
					local saveDict = getSaveDict(entry, lastSuccessfullySavedStateSignal)

					local backgroundAssetId
					if FFlagAXBackgroundsPersistence then
						backgroundAssetId = entry.equipped.BackgroundAssetId
					end

					local flag = saveDict.Background == true and backgroundAssetId ~= nil
					local backgroundAssetId2
					if AvatarExperienceFlags.FFlagAXProfileConfigurationMultiFieldApply then
						backgroundAssetId2 = { BackgroundAssetId = backgroundAssetId }
					else
						backgroundAssetId2 = backgroundAssetId
					end

					local found = false
					if FFlagAXBackgroundsPersistence then
						saveDict = Cryo.Dictionary.join(saveDict, { Background = Cryo.None })
						for _, save in saveDict do
							if save then
								found = true
								break
							end
						end
					end

					if flag and not found then
						saveProfileConfiguration(backgroundAssetId2)
							:andThen(function()
								fn6(false)
								callback4(
									humanoidDescriptionForCharacterData,
									humanoidDescriptionForCharacterData,
									entry,
									lastSuccessfullySavedStateSignal,
									saveDict
								)
								resolve()
							end)
							:catch(function()
								fn6(false)
								callback5(SaveStatusEnum.Failure)
								reject()
							end)
						return
					end

					local v = if flag then saveProfileConfiguration(backgroundAssetId2) else nil

					local gearAssetId = getGearAssetIdFromEquippedAssets(entry.equipped.EquippedAssets)
					saveAvatar(humanoidDescriptionForCharacterData, entry2, saveDict, gearAssetId)
						:andThen(function(p)
							fn6(false)

							local function finishSuccess(p2) -- 3 equivalent calls inferred from this helper
								callback4(
									humanoidDescriptionForCharacterData,
									p.humanoidDescriptionWithValidAssets,
									p2,
									lastSuccessfullySavedStateSignal,
									saveDict
								)
								resolve()
							end

							if v then
								v:andThen(function()
									finishSuccess(entry) -- inferred equivalent call
								end, function()
									finishSuccess(Cryo.Dictionary.join(entry, { -- inferred equivalent call
										equipped = Cryo.Dictionary.join(entry.equipped, {
											BackgroundAssetId = if lastSuccessfullySavedStateSignal.equipped.BackgroundAssetId ~= nil
												then lastSuccessfullySavedStateSignal.equipped.BackgroundAssetId
												else Cryo.None,
										}),
									}))
								end)
							else
								finishSuccess(entry) -- inferred equivalent call
							end
						end)
						:catch(function(_)
							fn6(false)

							if timeoutStatusStore then
								timeoutStatusStore.fetchStatus()
							end

							callback5(SaveStatusEnum.Failure)
							reject()
						end)
				end
			end)
		end,
		{
			timeoutStatusStore,
			getHistorySignal,
			getCurrentHistoryIndexSignal,
			fn3,
			fn4,
			fn5,
			callback3,
			callback5,
			fn6,
		}
	)

	if FFlagAXEnableManualSavingBlockingPrompt then
		local callback6 = React.useCallback(function(name: string)
			return function()
				trySaveAvatar():finally(function()
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.to(navigationCommands.fromLegacyPage({
							name = name,
							skipSaveBlockingPrompt = true,
						}))
					else
						dispatch(NavigateToRoute({ { name = name, skipSaveBlockingPrompt = true } }))
					end
				end)
			end
		end, { trySaveAvatar, dispatch })

		local callback7 = React.useCallback(
			function(name: string)
				return function()
					task.spawn(function()
						local lastSuccessfullySavedStateSignal = getLastSuccessfullySavedStateSignal(false)
						if FFlagSplitPaneAvatarInitialSnapshot and lastSuccessfullySavedStateSignal ~= nil then
							equippedAvatarOutfitIdStore.setLastEquippedAvatarOutfitId(
								lastSuccessfullySavedStateSignal.lastEquippedOutfitId or ""
							)
						end

						dispatch(CharacterHistoryStateChangeButtonActivated(lastSuccessfullySavedStateSignal))

						task.wait()
						if FFlagSignalsNavP3Dispatch then
							navigationCommands.to(navigationCommands.fromLegacyPage({
								name = name,
								skipSaveBlockingPrompt = true,
							}))
						else
							dispatch(NavigateToRoute({ { name = name, skipSaveBlockingPrompt = true } }))
						end
					end)
				end
			end,
			{
				dispatch,
				getLastSuccessfullySavedStateSignal,
				if FFlagSplitPaneAvatarInitialSnapshot then equippedAvatarOutfitIdStore else nil,
			}
		)

		local callback8 = React.useCallback(
			function(options, p)
				local routeName = (options or {}).routeName
				local params = (options or {}).params

				if
					options.type == Actions.Back
					and not options.immediate
					and p.routes[#p.routes]
					and p.routes[#p.routes].routeName == AvatarScreen.SaveAvatarOnLeaveAvatarExperiencePrompt
				then
					return true, nil
				end

				if
					options.type == Actions.Navigate
					and byRouteName[routeName] ~= nil
					and (params == nil or tutils.fieldCount(params) == 0)
					and getSaveEligibilityStatusSignal(false) == SaveStatusEnum.Eligible
				then
					if
						p.routes[#p.routes]
						and p.routes[#p.routes].routeName == AvatarScreen.SaveAvatarOnLeaveAvatarExperiencePrompt
					then
						return true, nil
					end

					local joined = Cryo.List.join(p.routes, {
						{
							key = AvatarScreen.SaveAvatarOnLeaveAvatarExperiencePrompt,
							routeName = AvatarScreen.SaveAvatarOnLeaveAvatarExperiencePrompt,
							params = {
								saveAndContinue = callback6(routeName),
								continueWithoutSave = callback7(routeName),
							},
						},
					})

					return true, Cryo.Dictionary.join(p, {
						routes = joined,
						index = #joined,
					})
				end

				return false, nil
			end,
			{
				getSaveEligibilityStatusSignal,
				callback6,
				callback7,
			}
		)

		React.useEffect(function()
			navigation.dispatch(
				RegisterCustomGetStateForAction(
					CustomGetStateForAction.HandlerId.BlockAXExitOnUnsavedChanges,
					callback8
				)
			)
		end, { navigation, callback8 })
	end

	local v
	local fn8
	if FFlagAXMomentsLookTryOnDelayAutoSave then
		local ref = React.useRef(nil)
		v = ref

		local callback6 = React.useCallback(function(p: number?)
			if ref.current ~= nil then
				clearTimeout(ref.current)
				ref.current = nil
			end
			if p == nil then
				return
			end
			ref.current = setTimeout(function()
				ref.current = nil
				local saveEligibilityStatusSignal = getSaveEligibilityStatusSignal(false)

				if
					saveEligibilityStatusSignal == SaveStatusEnum.Eligible
					or saveEligibilityStatusSignal == SaveStatusEnum.HasTryOns
				then
					trySaveAvatar()
				end
			end, p)
		end, { trySaveAvatar, getSaveEligibilityStatusSignal })
		fn8 = callback6

		React.useEffect(function()
			return function()
				callback6(nil)
			end
		end, {})
	end

	React.useEffect(function()
		return Signals.createEffect(function(p)
			local historySignal = getHistorySignal(p)
			local entry = historySignal[#historySignal]
			if entry and signal3(false) then
				local saveEligibilityStatusSignal = getSaveEligibilityStatusSignal(false)

				if
					saveEligibilityStatusSignal == SaveStatusEnum.Eligible
					or saveEligibilityStatusSignal == SaveStatusEnum.HasTryOns
				then
					if FFlagAXMomentsLookTryOnDelayAutoSave and v and fn8 and signal4 and signal4(false) ~= nil then
						if v.current == nil then
							fn8(signal4(false))
						end
					else
						trySaveAvatar()
					end
				end
			end
		end)
	end, {})

	local autoSaveNextNewSaveData = React.useCallback(
		function(p: number?)
			if FFlagAXMomentsLookTryOnDelayAutoSave and fn7 then
				fn7(p)
				if v and v.current ~= nil and fn8 then
					fn8(p)
				end
			end
			fn6(true)
		end,
		{
			fn6,
			if FFlagAXMomentsLookTryOnDelayAutoSave then fn7 else nil,
			if FFlagAXMomentsLookTryOnDelayAutoSave then fn8 else nil,
		}
	)

	return React.useMemo(
		function()
			return {
				captureAppearanceSnapshot = if FFlagSplitPaneAvatarInitialSnapshot then callback else nil,

				restoreAppearanceSnapshot = if FFlagSplitPaneAvatarInitialSnapshot then callback2 else nil,

				getHistorySignal = getHistorySignal,
				getCurrentHistoryIndexSignal = getCurrentHistoryIndexSignal,
				updateHistoryIndexAndGetCharacterData = updateHistoryIndexAndGetCharacterData,
				getLastSuccessfullySavedStateSignal = getLastSuccessfullySavedStateSignal,
				getSaveEligibilityStatusSignal = getSaveEligibilityStatusSignal,
				trySaveAvatar = trySaveAvatar,
				autoSaveNextNewSaveData = autoSaveNextNewSaveData,
			}
		end,
		{
			getHistorySignal,
			getCurrentHistoryIndexSignal,
			updateHistoryIndexAndGetCharacterData,
			getLastSuccessfullySavedStateSignal,
			getSaveEligibilityStatusSignal,
			trySaveAvatar,
			autoSaveNextNewSaveData,
			if FFlagSplitPaneAvatarInitialSnapshot then callback else nil,
			if FFlagSplitPaneAvatarInitialSnapshot then callback2 else nil,
		}
	)
end

return useAvatarSaveContextProviderValue