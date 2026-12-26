local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local Types = require(parent.SquadsCore.Types)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore

local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local createScheduledSquad = require(parent.SquadsCore.Thunks).createScheduledSquad
local EventNames = require(parent.SquadsCore.EventNames)
local SquadPromptResponse = require(parent.SquadsCore.Enums).SquadPromptResponse
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local updateScheduledSquad = require(parent.SquadsCore.NetworkRequests).updateScheduledSquad

local function ScheduledSquadSheet(props)
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local dispatch = useDispatch()
	local localUserId = useLocalUserId()
	local store = useStore()
	local localization = useLocalization({
		cancelText = "CommonUI.Controls.Action.Cancel",
		deleteText = "Feature.Chat.Action.Delete",
		fieldIsRequiredText = "Feature.Squads.Label.ThisFieldIsRequired",
		saveText = "Feature.Chat.Action.Save",
		scheduledPartyText = "Feature.Squads.Label.ScheduledParty",
		scheduleAPartyText = "Feature.Squads.Action.ScheduleAParty",
		startTimeText = "Feature.Squads.Label.StartTime",
		titleText = "Feature.Squads.Description.Title",
	})

	local startTime, setStartTime = React.useState(
		if props.scheduledSquad and props.scheduledSquad.startTime then props.scheduledSquad.startTime else nil
	)
	local hasError, setHasError = React.useState(false)
	local title, setTitle = React.useState(if props.scheduledSquad then props.scheduledSquad.title else "")
	local state, setState = React.useState(false)
	if state then local _fieldIsRequiredText = localization.fieldIsRequiredText end

	React.useEffect(function()
		setStartTime(
			if props.scheduledSquad and props.scheduledSquad.startTime then props.scheduledSquad.startTime else nil
		)
		setHasError(false)
		setState(false)
	end, { props.isOpen, props.scheduledSquad and props.scheduledSquad.startTime })

	local v = props.scheduledSquad and tostring(props.scheduledSquad.initiatorId) == tostring(localUserId)

	local startDate = DateTime.now()
	local localTime = startDate:ToLocalTime()

	local callback = React.useCallback(function()
		props.onClose()
		squadExternalContract.setSquadPrompt(store, {
			hideCancelButton = true,
			promptType = SquadPromptType.Error,
		})
	end, { props.onClose, squadExternalContract.setSquadPrompt, store })

	React.useCallback(function(p)
		if state then
			setState(false)
		end

		setTitle(p)
	end, { state, setState, setTitle })

	local callback2 = React.useCallback(function(key: number, p: number)
		local list = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
		if key == 2 and (p % 4 == 0 and p % 100 ~= 0 or p % 400 == 0) then
			return 29
		end

		return list[key]
	end, {})

	local onChanged = React.useCallback(function(object, _)
		if object and hasError then
			setHasError(false)
		end

		setStartTime(if object then object:ToIsoDate() else nil)
	end, { setHasError, setStartTime, hasError })

	local onActivated = React.useCallback(
		function()
			local flag = false
			if startTime then
				local dateTime = DateTime.fromIsoDate(startTime)
				if dateTime and dateTime.UnixTimestampMillis < DateTime.now().UnixTimestampMillis then
					setHasError(true)
					flag = true
				end
			else
				setHasError(true)
				flag = true
			end

			if not flag then
				if v and props.scheduledSquad then
					updateScheduledSquad({
						scheduledGroupUpId = props.scheduledSquad and props.scheduledSquad.scheduledGroupUpId,
						title = title,
						startTime = startTime,
					}, props.onClose, callback)

					squadExternalContract.fireSquadAnalytics(EventNames.SquadPromptResponded, {
						promptType = SquadPromptType.ScheduleSquad,
						scheduledSquadId = props.scheduledSquad and props.scheduledSquad.scheduledGroupUpId,
						squadLocation = squadExternalContract.squadLocation,
						responseType = SquadPromptResponse.Update,
					})
				else
					props.onClose()
					dispatch(createScheduledSquad({
						parentChannelId = props.conversationId or "",
						title = title,
						startTime = startTime,
					}, squadExternalContract.setSquadPrompt))

					squadExternalContract.fireSquadAnalytics(EventNames.SquadPromptResponded, {
						promptType = SquadPromptType.ScheduleSquad,
						squadLocation = squadExternalContract.squadLocation,
						responseType = SquadPromptResponse.Create,
					})
				end
			end
		end,
		{
			callback,
			false,
			v,
			props.conversationId,
			props.scheduledSquad,
			props.onClose,
			startTime,
			setHasError,
			setState,
			state,
			title,
			squadExternalContract.setSquadPrompt,
			squadExternalContract.fireSquadAnalytics,
			squadExternalContract.squadLocation,
		}
	)

	local callback3 = React.useCallback(function()
		local day = localTime.Day

		local v
		if localTime.Month + 6 > 12 then
			v = (localTime.Month + 6) % 12
		else
			v = localTime.Month + 6
		end
		local v2 = if localTime.Month + 6 > 12 then localTime.Year + 1 else localTime.Year

		local result = callback2(v, v2)
		if day > result then
			return DateTime.fromLocalTime(v2, v, result)
		end
		return DateTime.fromLocalTime(v2, v, day)
	end, { localTime, callback2 })

	local onActivated2 = React.useCallback(
		function()
			props.onClose()

			squadExternalContract.fireSquadAnalytics(EventNames.SquadPromptResponded, {
				promptType = SquadPromptType.ScheduleSquad,
				scheduledSquadId = props.scheduledSquad and props.scheduledSquad.scheduledGroupUpId,
				squadLocation = squadExternalContract.squadLocation,
				responseType = SquadPromptResponse.Cancel,
			})
		end,
		{
			props.scheduledSquad and props.scheduledSquad.scheduledGroupUpId,
			squadExternalContract.fireSquadAnalytics,
			props.onClose,
			squadExternalContract.squadLocation,
		}
	)

	return React.createElement(Sheet.Root, {
		onClose = props.onClose,
		isOpen = props.isOpen,
		preferCenterSheet = true,
		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-scheduled-party-sheet" or nil,
	}, {
		Header = React.createElement(Sheet.Header, {}, {
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				Text = localization.scheduleAPartyText,
				tag = "size-full-0 auto-y text-wrap text-heading-medium text-align-x-left",
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-scheduled-party-sheet--title" or nil,
			}),
		}),
		Content = React.createElement(Sheet.Content, {}, {
			TitleInput = nil,

			DateTimePicker = React.createElement(Foundation.DateTimePicker, {
				defaultDates =
					if v and props.scheduledSquad then DateTime.fromIsoDate(props.scheduledSquad.startTime) else nil,

				hasError = hasError,
				LayoutOrder = 2,
				isRequired = true,
				label = localization.startTimeText,
				onChanged = onChanged,
				selectableDateRange = {
					endDate = callback3(),
					startDate = startDate,
				},
				variant = Foundation.Enums.DateTimePickerVariant.SingleWithTime,
				width = UDim.new(1, 0),
				testId = FFlagSquadsEnableFoundationTestIds
					and "--social-squad-scheduled-party-sheet--start-time-picker"
					or nil,
			}),
		}),
		Action = React.createElement(Sheet.Actions, {}, {
			ActionList = React.createElement(
				View,
				{ tag = "col auto-y gap-small size-full-0" },
				{
					ConfirmButton = React.createElement(Foundation.Button, {
						LayoutOrder = 1,
						isDisabled = if v and props.scheduledSquad
							then props.scheduledSquad.startTime == startTime and props.scheduledSquad.title == title
							else false,

						onActivated = onActivated,
						text = localization.saveText,
						variant = Foundation.Enums.ButtonVariant.Emphasis,
						width = UDim.new(1, 0),
						testId = FFlagSquadsEnableFoundationTestIds
							and "--social-squad-scheduled-party-sheet--save-button"
							or nil,
					}),
					CancelButton = React.createElement(Foundation.Button, {
						LayoutOrder = 2,
						onActivated = onActivated2,
						text = localization.cancelText,
						variant = Foundation.Enums.ButtonVariant.Standard,
						width = UDim.new(1, 0),
						testId = FFlagSquadsEnableFoundationTestIds
							and "--social-squad-scheduled-party-sheet--cancel-button"
							or nil,
					}),
				}
			),
		}),
	})
end

return ScheduledSquadSheet