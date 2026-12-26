local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local Button = Foundation.Button
local Text = Foundation.Text
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local GoalLockedActionId = require(BuildExperience.Analytics.Goals.GoalLockedActionId)
local GoalTypes = require(BuildExperience.Analytics.Goals.GoalTypes)
local useGoalLockedTelemetry = require(script.Parent.useGoalLockedTelemetry)

local function GoalLockedContent(props)
	local testId = props.testId or "GoalLockedContent"
	local locked = props.locked
	local actions = locked.actions
	local goalId = props.goalId
	local universeId = props.universeId

	local function getEligibleHandler(p) -- 2 equivalent calls inferred from this helper
		if p == nil or props.actionHandlers == nil then
			return nil
		end
		local actionHandler = props.actionHandlers[p.id]
		return if actionHandler ~= nil and actionHandler.isEligible then actionHandler else nil
	end

	local v
	local eligibleHandler
	local secondary
	local eligibleHandler2
	if actions ~= nil then
		v = actions.primary
		eligibleHandler = getEligibleHandler(actions.primary) -- inferred equivalent call
		secondary = actions.secondary
		eligibleHandler2 = getEligibleHandler(actions.secondary) -- inferred equivalent call
		if eligibleHandler == nil then
			v = secondary
			eligibleHandler = eligibleHandler2
			secondary = nil
			eligibleHandler2 = nil
		end
	end

	local v2 = { message = locked.messageKey }
	local id
	local secondaryId
	if v ~= nil and eligibleHandler ~= nil then
		v2.primary = v.textKey
		id = v.id
	end
	if secondary ~= nil and eligibleHandler2 ~= nil then
		v2.secondary = secondary.textKey
		secondaryId = secondary.id
	end
	local localization = useLocalization(v2)
	local goalLockedTelemetry = useGoalLockedTelemetry(universeId, goalId, id, secondaryId)

	local children = {}
	if v ~= nil and eligibleHandler ~= nil then
		children.Primary = React.createElement(Button, {
			LayoutOrder = 1,
			text = localization.primary,
			size = InputSize.Small,
			variant = ButtonVariant.SoftEmphasis,
			fillBehavior = FillBehavior.Fill,
			width = UDim.new(1, 0),
			onActivated = function()
				goalLockedTelemetry("primary", v.id)
				eligibleHandler.onActivate()
			end,
			testId = `{testId}.Primary`,
		})

		if secondary ~= nil and eligibleHandler2 ~= nil then
			children.Secondary = React.createElement(Button, {
				LayoutOrder = 2,
				text = localization.secondary,
				size = InputSize.Small,
				variant = ButtonVariant.Standard,
				fillBehavior = FillBehavior.Fill,
				width = UDim.new(1, 0),
				onActivated = function()
					goalLockedTelemetry("secondary", secondary.id)
					eligibleHandler2.onActivate()
				end,
				testId = `{testId}.Secondary`,
			})
		end
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-medium size-full-0 auto-y",
		testId = testId,
	}, {
		Message = React.createElement(Text, {
			LayoutOrder = 1,
			Text = localization.message,
			tag = "size-full-0 auto-y text-body-medium text-align-x-center content-default",
			testId = `{testId}.Message`,
		}),
		Actions = if eligibleHandler ~= nil
			then React.createElement(View, {
				LayoutOrder = 2,
				tag = "row gap-small size-full-0 auto-y",
				testId = `{testId}.Actions`,
			}, children)
			else nil,
	})
end

return GoalLockedContent