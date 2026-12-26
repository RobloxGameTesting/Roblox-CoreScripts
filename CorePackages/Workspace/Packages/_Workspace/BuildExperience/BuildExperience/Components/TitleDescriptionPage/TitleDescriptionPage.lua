local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local GameConfigurationActions = require(BuildExperience.utils.GameConfigurationActions)
local ConfigurationActionTelemetry = require(BuildExperience.Telemetry.ConfigurationActionTelemetry)
local FFlagBuildExperienceActionOutcomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceActionOutcomeTelemetry)

local FFlagBuildExperienceTitleDescriptionSaveFooter = require(BuildExperience.Flags.FFlagBuildExperienceTitleDescriptionSaveFooter)
local OverflowMenuPageShell = require(BuildExperience.Components.BuildPillMenu.OverflowMenuPageShell)

local Button = Foundation.Button
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local TextArea = Foundation.TextArea
local TextInput = Foundation.TextInput
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize

local Action = ConfigurationActionTelemetry.Action
local FailureReason = ConfigurationActionTelemetry.FailureReason

local function isSameText(logged, title: string, description: string): boolean -- 2 equivalent calls inferred from this helper
	return logged ~= nil and logged.title == title and logged.description == description
end

local function getSaveParameters(saved, title: string, description: string) -- 2 equivalent calls inferred from this helper
	return {
		changedFields = ConfigurationActionTelemetry.getChangedFields(
			title ~= saved.title,
			description ~= saved.description
		),
	}
end

local function logSaveSuccess(ref, universeId: number, title: string, description: string)
	local current = ref.current
	if current.loggedSuccess and isSameText(current.logged, title, description) then -- inferred equivalent call
		return
	end
	ConfigurationActionTelemetry.sendSuccess(
		Action.ExperienceDetailsSave,
		{ universeId = universeId },
		nil,
		getSaveParameters(current.saved, title, description) -- inferred equivalent call
	)
	local v = { title = title, description = description }
	ref.current = { saved = v, logged = v, loggedSuccess = true }
end

local function logSaveFailure(ref, universeId: number, title: string, description: string, err)
	local current = ref.current
	if isSameText(current.logged, title, description) then -- inferred equivalent call
		return
	end
	ConfigurationActionTelemetry.sendFailure(
		Action.ExperienceDetailsSave,
		{ universeId = universeId },
		{ reason = FailureReason.RequestFailed, error = err },
		nil,
		getSaveParameters(current.saved, title, description) -- inferred equivalent call
	)
	ref.current = {
		saved = current.saved,
		logged = { title = title, description = description },
		loggedSuccess = false,
	}
end

local function TitleDescriptionPage(props)
	local testId = props.testId or "title-description-page"
	local titleText = props.titleText or ""
	local descriptionText = props.descriptionText or ""
	local text, setText = React.useBinding(titleText)
	local text2, setText2 = React.useBinding(descriptionText)
	local localization = useLocalization({
		descriptionLabel = LocalizationStrings.TITLE_DESCRIPTION_DESCRIPTION_LABEL,
		title = LocalizationStrings.TITLE_DESCRIPTION_TITLE,
		titleLabel = LocalizationStrings.TITLE_DESCRIPTION_TITLE_LABEL,
	})
	local descriptionLabel = localization.descriptionLabel
	local title = localization.title
	local titleLabel = localization.titleLabel

	local ref = if FFlagBuildExperienceActionOutcomeTelemetry
		then React.useRef({
			saved = { title = titleText, description = descriptionText },
			logged = nil,
			loggedSuccess = false,
		})
		else nil

	local onFocusLost = React.useCallback(
		function()
			local universeId = props.universeId
			if universeId == nil then
				return
			end

			local value = text:getValue()
			local value2 = text2:getValue()
			if value == titleText and value2 == descriptionText then
				return
			end

			local result = GameConfigurationActions.updateTitleDescription(universeId, value, value2)
			if FFlagBuildExperienceActionOutcomeTelemetry then
				result = result:andThen(function()
					logSaveSuccess(ref, universeId, value, value2)
				end)
			end
			result:catch(function(err)
				warn(`[BuildExperience] Failed to save title and description: {tostring(err)}`)
				if FFlagBuildExperienceActionOutcomeTelemetry then
					logSaveFailure(ref, universeId, value, value2, err)
				end
			end)
		end,
		{
			text2,
			descriptionText,
			titleText,
			props.universeId,
			text,
		}
	)

	React.useEffect(function()
		return onFocusLost
	end, { onFocusLost })

	local onActivated = React.useCallback(function()
		onFocusLost()
		props.onBack()
	end, { props.onBack, onFocusLost })

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = {
			["composition-layout-detail"] = true,
			["col align-x-center size-full bg-surface-0"] = true,
		},
		testId = testId,
	}, {
		Header = React.createElement(View, {
			LayoutOrder = 1,
			tag = "composition-content-header row align-y-center gap-small size-full-0 auto-y padding-y-medium",
			testId = `{testId}-header`,
		}, {
			Back = React.createElement(IconButton, {
				LayoutOrder = 1,
				icon = IconName.ArrowLargeLeft,
				isCircular = true,
				onActivated = onActivated,
				size = InputSize.Medium,
				variant = ButtonVariant.Utility,
				testId = `{testId}-back`,
			}),
			Title = React.createElement(Text, {
				LayoutOrder = 2,
				Text = title,
				tag = "fill auto-y text-heading-medium text-align-x-left text-truncate-end content-emphasis",
			}),
		}),
		Content = React.createElement(View, {
			LayoutOrder = 2,
			tag = "composition-content-body col gap-xlarge size-full-0 auto-y padding-y-large",
			testId = `{testId}-content-body`,
		}, {
			TitleInput = React.createElement(TextInput, {
				LayoutOrder = 1,
				label = titleLabel,
				placeholder = props.titlePlaceholder,
				text = text,
				width = UDim.new(1, 0),
				onChanged = setText,
				onFocusLost = onFocusLost,
				testId = `{testId}-title-input`,
			}),
			DescriptionInput = React.createElement(TextArea, {
				LayoutOrder = 2,
				label = descriptionLabel,
				placeholder = props.descriptionPlaceholder,
				text = text2,
				width = UDim.new(1, 0),
				numLines = 4,
				onChanged = setText2,
				onFocusLost = onFocusLost,
				testId = `{testId}-description-input`,
			}),
		}),
	})
end

local function TitleDescriptionSavePage(props)
	local testId = props.testId or "title-description-page"
	local titleText = props.titleText or ""
	local descriptionText = props.descriptionText or ""
	local text, setText = React.useBinding(titleText)
	local text2, setText2 = React.useBinding(descriptionText)
	local localization = useLocalization({
		descriptionLabel = LocalizationStrings.TITLE_DESCRIPTION_DESCRIPTION_LABEL,
		save = LocalizationStrings.TITLE_DESCRIPTION_SAVE,
		saveError = LocalizationStrings.TITLE_DESCRIPTION_SAVE_ERROR,
		title = LocalizationStrings.TITLE_DESCRIPTION_TITLE,
		titleLabel = LocalizationStrings.TITLE_DESCRIPTION_TITLE_LABEL,
	})

	local ref = if FFlagBuildExperienceActionOutcomeTelemetry
		then React.useRef({
			saved = { title = titleText, description = descriptionText },
			logged = nil,
			loggedSuccess = false,
		})
		else nil

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)

	local onClose = React.useCallback(function()
		props.onBack()
	end, { props.onBack })

	local onActivated = React.useCallback(
		function()
			local universeId = props.universeId
			local value = text:getValue()
			local value2 = text2:getValue()
			if universeId == nil or value == titleText and value2 == descriptionText then
				onClose()
				return
			end

			setState(true)
			setState2(false)

			local result = GameConfigurationActions.updateTitleDescription(universeId, value, value2)
			if FFlagBuildExperienceActionOutcomeTelemetry then
				result = result:andThen(function()
					logSaveSuccess(ref, universeId, value, value2)
				end)
			end
			result = result:andThen(function()
				setState(false)
				onClose()
			end)
			result:catch(function(err)
				warn(`[BuildExperience] Failed to save title and description: {tostring(err)}`)
				if FFlagBuildExperienceActionOutcomeTelemetry then
					logSaveFailure(ref, universeId, value, value2, err)
				end
				setState(false)
				setState2(true)
			end)
		end,
		{ onClose, text, text2, titleText, descriptionText, props.universeId }
	)

	return React.createElement(OverflowMenuPageShell, {
		layoutOrder = props.layoutOrder,
		title = localization.title,
		onClose = onClose,
		isCloseDisabled = state,
		testId = testId,
		content = React.createElement(
			View,
			{ tag = "col gap-xlarge size-full-0 auto-y padding-y-large" },
			{
				TitleInput = React.createElement(TextInput, {
					LayoutOrder = 1,
					isDisabled = state,
					label = localization.titleLabel,
					placeholder = props.titlePlaceholder,
					text = text,
					width = UDim.new(1, 0),
					onChanged = function(p: string)
						setText(p)
						setState2(false)
					end,
					testId = `{testId}-title-input`,
				}),
				DescriptionInput = React.createElement(TextArea, {
					LayoutOrder = 2,
					isDisabled = state,
					label = localization.descriptionLabel,
					placeholder = props.descriptionPlaceholder,
					text = text2,
					width = UDim.new(1, 0),
					numLines = 6,
					onChanged = function(p: string)
						setText2(p)
						setState2(false)
					end,
					testId = `{testId}-description-input`,
				}),
				SaveRow = React.createElement(
					View,
					{ LayoutOrder = 3, tag = "row align-x-right align-y-center gap-medium size-full-0 auto-y" },
					{
						Error = if state2
							then React.createElement(Text, {
								LayoutOrder = 1,
								Text = localization.saveError,
								tag = "fill auto-y text-body-small text-wrap text-align-x-left content-alert",
								testId = `{testId}-save-error`,
							})
							else nil,

						Save = React.createElement(Button, {
							LayoutOrder = 2,
							isLoading = state,
							onActivated = onActivated,
							size = InputSize.Small,
							testId = `{testId}-save`,
							text = localization.save,
							variant = ButtonVariant.Emphasis,
							width = UDim.new(0.5, 0),
						}),
					}
				),
			}
		),
	})
end

if FFlagBuildExperienceTitleDescriptionSaveFooter then
	return TitleDescriptionSavePage
end
return TitleDescriptionPage