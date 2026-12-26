local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Icon = Foundation.Icon
local IconVariant = Foundation.Enums.IconVariant
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local InlineSurveyTypes = require(OnPlatformSurveys.Types.InlineSurveyTypes)

local v = {}

local list = {
	{ id = "1", icon = "thumb-down" },
	{ id = "2", icon = "thumb-up" },
}

local function findChoice(question, id: string) -- 1 equivalent call inferred from this helper
	for _, choice in question.choices or v do
		if choice.id == id then
			return choice
		end
	end
	return nil
end

local function ThumbsQuestion(props)
	local tokens = useTokens()
	local question = props.question
	local answer = props.answer
	local isDisabled = props.isDisabled == true
	local choiceId = if answer.choiceIds ~= nil then answer.choiceIds[1] else nil
	local state, setState = React.useState(nil)

	local color3 = tokens.Color.Content.Default.Color3

	local children = {}
	for layoutOrder, item in list do
		local choice = findChoice(question, item.id) -- inferred equivalent call
		if choice == nil then
			continue
		end
		local flag = choiceId == item.id
		local flag2 = state == item.id
		local transparency = if flag then 0.75 elseif flag2 then 0.85 else 0.92
		children["Cell_" .. item.id] = React.createElement(View, {
			tag = "col align-x-center gap-small auto-xy",
			LayoutOrder = layoutOrder,
		}, {
			Button = React.createElement("TextButton", {
				Size = UDim2.fromOffset(76, 76),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Active = not isDisabled,
				Selectable = not isDisabled,
				LayoutOrder = 1,
				[React.Tag] = "data-testid=thumb-" .. item.id,
				[React.Event.Activated] = function()
					if isDisabled then
						return
					end

					props.onAnswerChanged({
						choiceIds = if flag then {} else { item.id },
					})
				end,
				[React.Event.MouseEnter] = function()
					setState(item.id)
				end,
				[React.Event.MouseLeave] = function()
					setState(function(id: string?)
						return if id ~= item.id then id else nil
					end)
				end,
			}, {
				Backplate = React.createElement(View, {
					tag = "size-full radius-circle",
					backgroundStyle = {
						Color3 = color3,
						Transparency = transparency,
					},
					ZIndex = 1,
				}),
				Icon = React.createElement(Icon, {
					name = item.icon,
					size = 40,
					variant = if flag then IconVariant.Filled else IconVariant.Regular,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					ZIndex = 2,
				}),
			}),
			Label = React.createElement(Text, {
				Text = choice.label,
				tag = "auto-xy text-body-medium text-align-x-center content-default",
				LayoutOrder = 2,
			}),
		})
	end

	return React.createElement(View, {
		tag = "row flex-around align-y-top size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, children)
end

return React.memo(ThumbsQuestion)