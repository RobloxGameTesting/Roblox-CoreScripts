local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Roact = dependencies.Roact
local Cryo = dependencies.Cryo
local UIBlox = dependencies.UIBlox
local getTextBoundsAsync = dependencies.Foundation.Utility.getTextBoundsAsync
local Components = SocialLibraries.Components
local AlertViewLabel = require(Components.AlertView.AlertViewLabel)
local AlertViewTextbox = require(Components.AlertView.AlertViewTextbox)
local AlertViewSoakArea = require(Components.AlertView.AlertViewSoakArea)
local FitFrameVertical = require(script.Parent.Parent.FitFrameVertical)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert

local AlertViewBuilder = Roact.Component:extend("AlertViewBuilder")

AlertViewBuilder.defaultProps = {
	bodyText = "",
	buttons = {},
	textboxes = {},
	displayTextbox = false,
	onActivated = function() end,
	onModalClose = function() end,
	onModalStayOpen = function() end,
	onModalOpen = function() end,
	title = "",
	childComponentWidth = 220,

	screenSize = Vector2.new(0, 0),

	soakAreaColor3 = Color3.fromRGB(255, 0, 255),
	soakAreaTransparency = 0.5,
	inputLengthExceeded = nil,
}

function AlertViewBuilder:init()
	local numTextboxes = 0
	self.refs = {}
	for k, _ in pairs(self.props.textboxes) do
		self.refs[k] = Roact.createRef()
		numTextboxes += 1
	end
	self.state = { numTextboxes = numTextboxes }

	self.isMounted = false
	self.textMeasurements = {}

	function self.flushTextMeasurements()
		for k, textMeasurement in self.textMeasurements do
			if self.props.textboxes[k] then
				for k2, v in textMeasurement do
					if v.height ~= nil or v.inFlight then
						continue
					end

					v.inFlight = true
					task.spawn(function()
						local textBoundsAsync = getTextBoundsAsync(
							v.text,
							v.font,
							v.fontSize,
							v.width
						)
						v.inFlight = false

						local textMeasurement = self.textMeasurements[k]
						if textBoundsAsync and self.isMounted and textMeasurement and textMeasurement[k2] == v then
							v.height = textBoundsAsync.Y
							self:setState(function(p)
								return {
									textMeasurementVersion = (p.textMeasurementVersion or 0) + 1,
								}
							end)
						end
					end)
				end
			else
				self.textMeasurements[k] = nil
			end
		end
	end

	function self.scheduleTextMeasurementFlush()
		if self.textMeasurementFlushScheduled then
			return
		end

		self.textMeasurementFlushScheduled = true
		task.defer(function()
			self.textMeasurementFlushScheduled = false
			if self.isMounted then
				self.flushTextMeasurements()
			end
		end)
	end

	function self.calcTextboxTextHeight(p, text: string?, key: string, key2: string)
		if not text or text == "" then
			local textMeasurement = self.textMeasurements[key]
			if textMeasurement then
				textMeasurement[key2] = nil
			end
			return 0
		end

		local fontSize = p.Font.Body.RelativeSize * p.Font.BaseSize
		local font = p.Font.Body.Font
		local childComponentWidth = self.props.childComponentWidth
		local textMeasurement = self.textMeasurements[key]
		if not textMeasurement then
			textMeasurement = {}
			self.textMeasurements[key] = textMeasurement
		end

		local entry = textMeasurement[key2]
		if
			entry
			and entry.text == text
			and entry.font == font
			and entry.fontSize == fontSize
			and entry.width == childComponentWidth
		then
			return if entry.height ~= nil then entry.height else fontSize
		end

		textMeasurement[key2] = {
			text = text,
			font = font,
			fontSize = fontSize,
			width = childComponentWidth,
			inFlight = false,
		}
		self.scheduleTextMeasurementFlush()
		return fontSize
	end
end

function AlertViewBuilder:didMount()
	self.isMounted = true
	self.flushTextMeasurements()

	if type(self.props.onModalOpen) == "function" then
		self.props.onModalOpen()
	end
end

function AlertViewBuilder:didUpdate()
	self.flushTextMeasurements()
end

function AlertViewBuilder:willUnmount()
	self.isMounted = false
end

function AlertViewBuilder:reset()
	for _, ref in pairs(self.refs) do
		if ref.current then
			ref.current.Text = ""
		end
	end
end

function AlertViewBuilder:makeButtonTable()
	local buttonTable = { buttons = {} }

	for layoutOrder, button in ipairs(self.props.buttons) do
		table.insert(buttonTable.buttons, {})
		local joined = Cryo.Dictionary.join(button, {
			props = Cryo.Dictionary.join(button.props, {
				layoutOrder = layoutOrder,
				onActivated = function()
					self.props.onActivated()
					local texts = {}
					for k, ref in pairs(self.refs) do
						texts[k] = ref.current and ref.current.Text or ""
					end
					local result = button.props.onActivated(texts)
					if result then
						self.props.onModalStayOpen()
					else
						self:reset()
						self:setState({ displayingModal = false })
						self.props.onModalClose()
					end
				end,
			}),
		})
		buttonTable.buttons[layoutOrder] = joined
	end

	return buttonTable
end

function AlertViewBuilder:makeTextboxList(p)
	local children = {}

	local color = p.Theme.TextDefault.Color
	if self.props.inputLengthExceeded then
		color = p.Theme.Alert.Color
	end

	for k, textbox in pairs(self.props.textboxes) do
		local yOffset = self.calcTextboxTextHeight(p, textbox.belowText, k, "belowText")
		local yOffset2 = self.calcTextboxTextHeight(p, textbox.warningText, k, "warningText")

		children[k] = Roact.createElement(FitFrameVertical, {
			width = UDim.new(1, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			LayoutOrder = textbox.LayoutOrder,
		}, {
			[k] = Roact.createElement(AlertViewTextbox, {
				onTextChanged = textbox.onTextChanged,
				PlaceholderText = textbox.PlaceholderText,
				Text = textbox.Text,
				LayoutOrder = 1,
				[Roact.Ref] = self.refs[k],
			}),
			[k .. " Below Text"] = textbox.belowText
				and textbox.belowText ~= ""
				and Roact.createElement(AlertViewLabel, {
					BackgroundTransparency = 1,
					Text = textbox.belowText,
					LayoutOrder = 2,
					TextXAlignment = textbox.belowTextAlignment or Enum.TextXAlignment.Left,
					Size = UDim2.new(1, 0, 0, yOffset),
					TextColor3 = color,
				})
				or nil,

			[k .. " Warning Text"] = textbox.warningText
				and textbox.warningText ~= ""
				and Roact.createElement(AlertViewLabel, {
					BackgroundTransparency = 1,
					Text = textbox.warningText,
					LayoutOrder = 3,
					TextXAlignment = Enum.TextXAlignment.Left,
					Size = UDim2.new(1, 0, 0, yOffset2),
					TextColor3 = p.Theme.Alert.Color,
				})
				or nil,
		})
	end

	return children
end

function AlertViewBuilder:makeMiddleContent(p)
	local textboxList = self:makeTextboxList(p)

	if self.state.numTextboxes == 0 then
		return nil
	end

	return function()
		return Roact.createElement(FitFrameVertical, {
			width = UDim.new(1, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
		}, {
			Textboxes = Roact.createElement(FitFrameVertical, {
				width = UDim.new(1, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, textboxList),
		})
	end
end

function AlertViewBuilder:render()
	assert(self.props.displayTextbox or not self.props.mandatoryInput)

	return UIBlox.Style.withStyle(function(p)
		local buttonTable = self:makeButtonTable()
		local middleContent = self:makeMiddleContent(p)

		local bodyText = self.props.bodyText ~= "" and self.props.bodyText or nil

		return Roact.createElement(AlertViewSoakArea, {
			BackgroundColor3 = self.props.soakAreaColor3,
			BackgroundTransparency = self.props.soakAreaTransparency,
			Visible = self.state.displayingModal,
		}, {
			alertView = Roact.createElement(InteractiveAlert, {
				title = self.props.title,
				bodyText = bodyText,
				middleContent = middleContent,
				buttonStackInfo = buttonTable,
				screenSize = self.props.screenSize,
			}),
		})
	end)
end

return AlertViewBuilder