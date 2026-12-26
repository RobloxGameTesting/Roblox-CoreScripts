local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)

local GetVersionInformationStore = require(BuildExperience.Stores.GetVersionInformationStore)
local ConfigurationActionTelemetry = require(BuildExperience.Telemetry.ConfigurationActionTelemetry)
local FFlagBuildExperienceActionOutcomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceActionOutcomeTelemetry)

local FFlagBuildExperienceTitleDescriptionSaveFooter = require(BuildExperience.Flags.FFlagBuildExperienceTitleDescriptionSaveFooter)
local VersionTitleDescriptionPageView = require(script.Parent.VersionTitleDescriptionPageView)

local DataStatus = DataHydration.DataStatus

local function useVersionTitleDescriptionPageViewModel(data)
	local versionInformationStore = GetVersionInformationStore()
	local placeVersionHistoryStore = PlaceVersionHistory.getPlaceVersionHistoryStore()
	local history = React.useMemo(function()
		return placeVersionHistoryStore.fetchHistory(data.placeId)
	end, { data.placeId, placeVersionHistoryStore })
	local signalState = SignalsReact.useSignalState(history.data)
	local signalState2 = SignalsReact.useSignalState(history.status)
	local signalState3 = SignalsReact.useSignalState(versionInformationStore.getDraft)
	local signalState4 = if signalState3 ~= nil and signalState3.placeId == data.placeId then signalState3 else nil
	local placeVersion = if signalState ~= nil then signalState.placeVersions[1] else nil
	local title = if placeVersion ~= nil then placeVersion.title else nil
	local description = if placeVersion ~= nil then placeVersion.description else nil
	local current = if signalState4 ~= nil then signalState4.title else title or ""
	local current2 = if signalState4 ~= nil then signalState4.description else description or ""
	local isReady = signalState2 == DataStatus.Ready or signalState2 == DataStatus.Failed
	local v = signalState4 ~= nil or isReady

	local titleText, setTitleText = React.useBinding("")
	local descriptionText, setDescriptionText = React.useBinding("")
	local ref = React.useRef("")
	local ref2 = React.useRef("")
	local state, setState = React.useState(nil)

	React.useEffect(
		function()
			if not v then
				return
			end

			local flag = titleText:getValue() ~= ref.current or descriptionText:getValue() ~= ref2.current
			if state == data.placeId and flag then
				return
			end

			ref.current = current
			ref2.current = current2
			setTitleText(current)
			setDescriptionText(current2)
			setState(data.placeId)
		end,
		{
			descriptionText,
			current2,
			current,
			state,
			v,
			data.placeId,
			titleText,
		}
	)

	local onFocusLost = React.useCallback(
		function()
			if state ~= data.placeId then
				return
			end

			local value = titleText:getValue()
			local value2 = descriptionText:getValue()
			if value == ref.current and value2 == ref2.current then
				return
			end

			versionInformationStore.setDraft(data.placeId, value, value2)
			if FFlagBuildExperienceActionOutcomeTelemetry then
				ConfigurationActionTelemetry.sendSuccess(
					ConfigurationActionTelemetry.Action.VersionDetailsSave,
					{ placeId = data.placeId },
					nil,
					{
						changedFields = ConfigurationActionTelemetry.getChangedFields(
							value ~= ref.current,
							value2 ~= ref2.current
						),
					}
				)
			end
			ref.current = value
			ref2.current = value2
		end,
		{
			descriptionText,
			state,
			data.placeId,
			titleText,
			versionInformationStore,
		}
	)

	if not FFlagBuildExperienceTitleDescriptionSaveFooter then
		React.useEffect(function()
			return onFocusLost
		end, { onFocusLost })
	end

	local onBack = React.useCallback(function()
		if not FFlagBuildExperienceTitleDescriptionSaveFooter then
			onFocusLost()
		end
		data.onBack()
	end, { data.onBack, onFocusLost })

	local onSave = if FFlagBuildExperienceTitleDescriptionSaveFooter
		then React.useCallback(function()
			onFocusLost()
			data.onBack()
		end, { data.onBack, onFocusLost })
		else onBack

	return {
		isReady = state == data.placeId,
		onBack = onBack,
		onDescriptionChanged = setDescriptionText,
		onFocusLost = onFocusLost,
		onSave = onSave,
		onTitleChanged = setTitleText,
		titleText = titleText,
		descriptionText = descriptionText,
		layoutOrder = data.layoutOrder,
		testId = data.testId,
	}
end

return useVersionTitleDescriptionPageViewModel