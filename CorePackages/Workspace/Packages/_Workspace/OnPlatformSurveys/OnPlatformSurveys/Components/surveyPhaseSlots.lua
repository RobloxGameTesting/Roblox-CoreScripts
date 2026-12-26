local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ButtonVariant = Foundation.Enums.ButtonVariant
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View

local FFlagInlineSurveyEnhancements = require(parent.SharedFlags).FFlagInlineSurveyEnhancements

local inlineSurveyHelpers = require(OnPlatformSurveys.Utils.inlineSurveyHelpers)
local Phase = require(OnPlatformSurveys.Enums.Phase)
local questionRenderers = require(OnPlatformSurveys.Components.Questions.questionRenderers)
local inlineSurveyReducer = require(OnPlatformSurveys.Hooks.inlineSurveyReducer)
local InlineSurveyTypes = require(OnPlatformSurveys.Types.InlineSurveyTypes)

local function LoadingBody(props)
	local size_600 = props.tokens.Size.Size_600
	return React.createElement(
		View,
		{ tag = "col gap-medium size-full-0 auto-y" },
		{
			Line1 = React.createElement(Skeleton, {
				radius = Radius.Medium,
				Size = UDim2.new(1, 0, 0, size_600),
				LayoutOrder = 1,
			}),
			Line2 = React.createElement(Skeleton, {
				radius = Radius.Medium,
				Size = UDim2.new(1, 0, 0, size_600),
				LayoutOrder = 2,
			}),
			Line3 = React.createElement(Skeleton, {
				radius = Radius.Medium,
				Size = UDim2.new(0.6, 0, 0, size_600),
				LayoutOrder = 3,
			}),
		}
	)
end

local function QuestionBody(props)
	local question = props.state.questions[props.state.index]
	local input = questionRenderers.renderQuestion({
		question = question,
		answer = props.state.answer,
		onAnswerChanged = props.onAnswerChanged,
		isDisabled = props.state.phase == Phase.Submitting,
		layoutOrder = 2,
	})

	return React.createElement(
		View,
		{ tag = "col gap-xlarge size-full-0 auto-y" },
		{
			Title = React.createElement(Text, {
				Text = question.title,
				tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left content-emphasis",
				LayoutOrder = 1,
			}),
			Input = input,
		}
	)
end

local function getSlots(props, data, tokens, data2)
	if props.phase == Phase.Invite then
		return {
			headerTitle = data.surveyTitle,
			body = React.createElement(Text, {
				Text = data.inviteBody,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
			}),
			primaryAction = {
				text = data.inviteAccept,
				variant = ButtonVariant.Emphasis,
				onActivated = data2.onAccept,
			},
		}
	elseif props.phase == Phase.Loading then
		return {
			headerTitle = nil,
			body = React.createElement(LoadingBody, { tokens = tokens }),
			primaryAction = nil,
		}
	elseif props.phase == Phase.Error then
		return {
			headerTitle = nil,
			body = React.createElement(Text, {
				Text = data.errorText,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
			}),
			primaryAction = {
				text = data.retry,
				variant = ButtonVariant.Standard,
				onActivated = data2.onRetry,
			},
		}
	elseif props.phase == Phase.Completed then
		return {
			headerTitle = data.completedTitle,
			body = nil,
			primaryAction = {
				text = data.done,
				variant = ButtonVariant.Emphasis,
				onActivated = data2.onDismiss,
			},
		}
	end
	if (props.phase == Phase.Started or props.phase == Phase.Submitting) and props.questions[props.index] ~= nil then
		local isSubmitting = props.phase == Phase.Submitting
		local body = React.createElement(QuestionBody, {
			state = props,
			onAnswerChanged = data2.onAnswerChanged,
		})

		if FFlagInlineSurveyEnhancements then
			local lastQuestion = inlineSurveyHelpers.isLastQuestion(props.questions, props.index, props.answer)

			local isDisabled = isSubmitting
				or not inlineSurveyHelpers.canAdvance(
					props.questions,
					props.index,
					props.answersByQuestionId,
					props.answer
				)
			return {
				headerTitle = data.surveyTitle,
				body = body,
				primaryAction = {
					text = if lastQuestion then data.send else data.next,
					variant = ButtonVariant.Emphasis,
					onActivated = data2.onSubmit,
					isLoading = isSubmitting,
					isDisabled = isDisabled,
				},
			}
		end

		local mergedCurrentAnswer = inlineSurveyHelpers.mergeCurrentAnswerIntoBatch(
			props.answersByQuestionId,
			props.questions[props.index],
			props.answer
		)
		local isDisabled = isSubmitting or not inlineSurveyHelpers.canSubmitAll(props.questions, mergedCurrentAnswer)
		return {
			headerTitle = data.surveyTitle,
			body = body,
			primaryAction = {
				text = data.send,
				variant = ButtonVariant.Emphasis,
				onActivated = data2.onSubmit,
				isLoading = isSubmitting,
				isDisabled = isDisabled,
			},
		}
	end

	return { headerTitle = nil, body = nil, primaryAction = nil }
end

return { getSlots = getSlots }