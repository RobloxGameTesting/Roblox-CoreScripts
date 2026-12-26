local CorePackages = game:GetService("CorePackages")
local TextService = game:GetService("TextService")
local ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")
local parent = script.Parent.Parent

local ShowHelpModalThunk = require(parent.Thunks.ShowHelpModalThunk)

local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization

local FeedbackBarHint = require(script.Parent.FeedbackBarHint)
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local t = require(CorePackages.Packages.t)
local Cryo = require(CorePackages.Packages.Cryo)

local withStyle = UIBlox.Core.Style.withStyle
local ButtonStack = UIBlox.App.Button.ButtonStack
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local RefinedFeedbackBar = Roact.PureComponent:extend("RefinedFeedbackBar")

local function GetTextSize(...)
	local textSize = TextService:GetTextSize(...)
	return textSize + Vector2.new(2, 2)
end

local leftHint = t.strictInterface({ text = t.string })

RefinedFeedbackBar.validateProps = t.strictInterface({ leftHint = leftHint })

function RefinedFeedbackBar:init()
	self.state = {
		barWidth = 0,
		hintStringsConcat = nil,
		requiredSpace = nil,
		hintRatios = nil,
	}

	function self.onExitFeedbackMode()
		ExperienceStateCaptureService:ToggleCaptureMode()
	end

	function self.openHelpModal()
		self.props.showHelpModal(true)
	end
end

function RefinedFeedbackBar:calculateHintRatios()
	local sum = 84
	local text = ""

	local result = {}
	local sum2 = 0
	local joined = Cryo.List.join({ self }, {})
	for _, v in ipairs(joined) do
		result[v.text] = GetTextSize(v.text, 17, 2, Vector2.new(10000, 10000)).X

		sum2 += result[v.text]

		sum = sum + 36 + 8

		text ..= v.text
	end

	for k, v in pairs(result) do
		result[k] = v / sum2
	end

	sum += math.max(#joined - 2, 0) * 40

	return result, sum, text
end

function RefinedFeedbackBar.getDerivedStateFromProps(props)
	local hintRatios, requiredSpace, hintStringsConcat = RefinedFeedbackBar.calculateHintRatios(props.leftHint)

	return {
		hintRatios = hintRatios,
		requiredSpace = requiredSpace,
		hintStringsConcat = hintStringsConcat,
	}
end

function RefinedFeedbackBar:calculateHintSize(p, p2)
	local difference = p - self.state.requiredSpace

	local max = p2.Header2.RelativeSize * p2.BaseSize
	local min = p2.Header2.RelativeMinSize * p2.BaseSize

	local x = GetTextSize(
		self.state.hintStringsConcat,
		min,
		p2.Header2.Font,
		Vector2.new(10000, 10000)
	).X

	if difference >= x then
		local x2 = GetTextSize(
			self.state.hintStringsConcat,
			max,
			p2.Header2.Font,
			Vector2.new(10000, 10000)
		).X
		local ratio = (max - min) / (x2 - x)
		local difference2 = max - ratio * x2

		return nil, math.clamp(difference * ratio + difference2, min, max)
	end

	local result = {}
	for k, hintRatio in pairs(self.state.hintRatios) do
		result[k] = hintRatio * difference
	end

	return result
end

function RefinedFeedbackBar:render()
	return withStyle(function(p)
		local theme = p.Theme
		local function makeHint(props)
			return Roact.createElement(FeedbackBarHint, props)
		end

		return Roact.createElement("Frame", {
			BorderSizePixel = 0,
			BackgroundTransparency = theme.BackgroundUIContrast.Transparency,
			BackgroundColor3 = theme.BackgroundUIContrast.Color,
			Size = UDim2.new(1, 0, 0, 72),
			Position = UDim2.fromScale(0, 1),
			AnchorPoint = Vector2.new(0, 1),
			[Roact.Change.AbsoluteSize] = function(guiObject)
				self:setState({ barWidth = guiObject.AbsoluteSize.X })
			end,
			[Roact.Event.AncestryChanged] = function(guiObject)
				self:setState({ barWidth = guiObject.AbsoluteSize.X })
			end,
		}, {
			Padding = Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 24),
				PaddingRight = UDim.new(0, 24),
			}),

			LeftFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.5, 1),
			}, {
				Roact.createElement("UIListLayout", {
					key = "Layout",
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 40),
				}),

				makeHint(self.props.leftHint),
			}),

			RightFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.35, 1),
				Position = UDim2.fromScale(1, 0),
				AnchorPoint = Vector2.new(1, 0),
			}, {
				Layout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 40),
				}),
				Buttons = withLocalization({
					helpButtonText = "CoreScripts.Feedback.FeedbackBar.HelpButton",
					exitFeedbackButtonText = "CoreScripts.Feedback.FeedbackBar.ExitFeedbackButton",
				})(function(p)
					return Roact.createElement(ButtonStack, {
						buttonHeight = 50,
						buttons = {
							{
								buttonType = ButtonType.Secondary,
								props = {
									onActivated = self.openHelpModal,
									text = p.helpButtonText,
								},
							},
							{
								buttonType = ButtonType.PrimarySystem,
								props = {
									isDisabled = false,
									onActivated = self.onExitFeedbackMode,
									text = p.exitFeedbackButtonText,
								},
							},
						},
						forcedFillDirection = Enum.FillDirection.Horizontal,
					})
				end),
			}),
		})
	end)
end

return RoactRodux.connect(function()
	return {}
end, function(callback)
	return {
		showHelpModal = function(p)
			callback(ShowHelpModalThunk(p))
		end,
	}
end)(RefinedFeedbackBar)