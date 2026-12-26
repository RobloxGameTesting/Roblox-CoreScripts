local CorePackages = game:GetService("CorePackages")
local TextService = game:GetService("TextService")
local Roact = require(CorePackages.Packages.Roact)

local defineFastFlag = game:DefineFastFlag("DevConsoleFixMultilineContext", false)

local Components = script.Parent.Parent.Parent.Components
local BannerButton = require(Components.BannerButton)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainWindow = Constants.DefaultFontSize.MainWindow
local Log = Constants.Font.Log
local IconHeight = Constants.LogFormatting.IconHeight
local TextFrameHeight = Constants.LogFormatting.TextFrameHeight
local TextFramePadding = Constants.LogFormatting.TextFramePadding
local MaxStringSize = Constants.LogFormatting.MaxStringSize

local function countTextLinesInKeyValuePair(text: string, text2: string) -- 2 equivalent calls inferred from this helper
	local _, count = string.gsub(`{text}: {text2}`, "\n", "")
	return count + 1
end

local function countContextLines(context, depth: number)
	local v = 0
	for k, item in context do
		if k ~= "_expanded" then
			local flag = type(item) == "table" and depth + 1 < 3

			if defineFastFlag and not flag then
				v += countTextLinesInKeyValuePair(tostring(k), tostring(item)) -- inferred equivalent call
			else
				v += 1
			end

			if flag and item._expanded then
				v += countContextLines(item, depth + 1)
			end
		end
	end
	return v
end

local LogOutput = Roact.Component:extend("LogOutput")

function LogOutput:init(p)
	local logData = p.initLogOutput and p.initLogOutput()

	function self.onCanvasChange()
		local current = self.ref.current
		if current then
			local canvasPosition = current.CanvasPosition
			local absoluteSize = current.AbsoluteSize
			if self.state.canvasPos ~= canvasPosition or self.state.absSize ~= absoluteSize then
				local y = current.CanvasPosition.Y + current.AbsoluteSize.Y
				local offset = current.CanvasSize.Y.Offset
				self:setState({
					canvasPos = canvasPosition,
					absSize = absoluteSize,
					autoScroll = y == offset,
				})
			end
		end
	end

	self.ref = Roact.createRef()

	self.state = {
		logData = logData,
		absSize = Vector2.new(),
		canvasPos = Vector2.new(),
		autoScroll = true,
		wordWrap = true,
	}
end

function LogOutput:willUpdate(_, _)
	self._canvasSignal:Disconnect()
	self._absSizeSignal:Disconnect()
end

function LogOutput:didUpdate()
	self._canvasSignal = self.ref.current:GetPropertyChangedSignal("CanvasPosition"):Connect(self.onCanvasChange)
	self._absSizeSignal = self.ref.current:GetPropertyChangedSignal("AbsoluteSize"):Connect(self.onCanvasChange)

	if self.state.autoScroll then
		local current = self.ref.current
		if current then
			local vector2 = Vector2.new(
				current.CanvasPosition.X,
				self.ref.current.CanvasSize.Y.Offset + self.ref.current.AbsoluteSize.Y
			)
			current.CanvasPosition = vector2
		end
	end
end

function LogOutput:didMount()
	self.logConnector = self.props.targetSignal:Connect(function(logData)
		if not self.state.autoScroll and logData:getSize() == logData:getMaxSize() then
			local canvasPos = self.state.canvasPos
			local y = canvasPos.Y
			local back = logData:back()

			if back then
				local v = back.Dims.Y
				local x = self.state.absSize.X - TextFrameHeight

				if self.state.wordWrap and x > 0 then
					v = math.ceil(back.Dims.Y * math.ceil(back.Dims.X / x))
				end

				y = math.max(0, y - v - TextFramePadding)
			end

			self:setState({
				logData = logData,
				canvasPos = Vector2.new(canvasPos.X, y),
			})
		else
			self:setState({ logData = logData })
		end
	end)

	self._canvasSignal = self.ref.current:GetPropertyChangedSignal("CanvasPosition"):Connect(self.onCanvasChange)
	self._absSizeSignal = self.ref.current:GetPropertyChangedSignal("AbsoluteSize"):Connect(self.onCanvasChange)

	local absoluteSize = self.ref.current.AbsoluteSize
	if absoluteSize.Magnitude > 0 then
		self:setState({ absSize = self.ref.current.AbsoluteSize })
	end
end

function LogOutput:willUnmount()
	self.logConnector:Disconnect()
	self.logConnector = nil
end

function LogOutput:render()
	local layoutOrder = self.props.layoutOrder
	local size = self.props.size

	local logData = self.state.logData
	local absSize = self.state.absSize
	local canvasPos = self.state.canvasPos
	local wordWrap = self.state.wordWrap

	local children = ({})

	local layoutOrder2 = 1
	local yOffset = 0

	if self.ref.current and logData then
		local x = absSize.X - TextFrameHeight
		local yOffset2 = -1
		local sum = 0

		local function createOnButtonPress(p) -- 1 equivalent call inferred from this helper
			return function()
				p.Expanded = not p.Expanded
				self:setState({})
			end
		end

		local function addContextEntries(children2, context, textColor: Color3, depth: number, p)
			if depth >= 3 then
				return
			end
			local keys = {}
			for key in context do
				if key ~= "_expanded" then
					table.insert(keys, key)
				end
			end
			table.sort(keys, function(a, b)
				return tostring(a) < tostring(b)
			end)

			local v = depth * 20 + 20

			for _, key in keys do
				local item = context[key]
				p.i += 1
				local i = p.i
				local text = `Ctx_{depth}_{tostring(key)}`

				if type(item) == "table" and depth + 1 < 3 then
					children2[text] = Roact.createElement(BannerButton, {
						size = UDim2.new(1, 0, 0, MainWindow),
						isExpanded = item._expanded,
						isExpandable = true,
						layoutOrder = i,
						hideLines = true,
						onButtonPress = function()
							item._expanded = not item._expanded
							self:setState({})
						end,
					}, {
						Label = Roact.createElement("TextLabel", {
							Text = `{tostring(key)}: \{...}`,
							TextSize = MainWindow,
							Font = Log,
							TextColor3 = textColor,
							BackgroundTransparency = 1,
							Size = UDim2.new(1, -(v + 20), 1, 0),
							Position = UDim2.fromOffset(v + 20, 0),
							TextXAlignment = Enum.TextXAlignment.Left,
						}),
					})

					if item._expanded then
						addContextEntries(children2, item, textColor, depth + 1, p)
					end
				elseif defineFastFlag then
					local result = countTextLinesInKeyValuePair(tostring(key), tostring(item)) -- inferred equivalent call
					children2[text] = Roact.createElement("TextLabel", {
						Text = `{tostring(key)}: {tostring(item)}`,
						TextSize = MainWindow,
						Font = Log,
						TextColor3 = textColor,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, result * MainWindow + (result - 1) * TextFramePadding),
						LayoutOrder = i,
						TextXAlignment = Enum.TextXAlignment.Left,
					}, {
						Padding = Roact.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, v + 20),
						}),
					})
				else
					children2[text] = Roact.createElement("TextLabel", {
						Text = `{tostring(key)}: {tostring(item)}`,
						TextSize = MainWindow,
						Font = Log,
						TextColor3 = textColor,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, MainWindow),
						LayoutOrder = i,
						TextXAlignment = Enum.TextXAlignment.Left,
					}, {
						Padding = Roact.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, v + 20),
						}),
					})
				end
			end
		end

		local iterator = logData:iterator()
		local v = iterator:next()
		while v do
			local v2 = v
			local message = v2.Message
			local charCount = v2.CharCount

			local yOffset3 = v2.Dims.Y
			if wordWrap and x > 0 then
				yOffset3 = math.ceil(v2.Dims.Y * math.ceil(v2.Dims.X / x))
			end

			local yOffset4 = 0
			if v2.Context then
				yOffset4 = MainWindow + TextFramePadding
				if v2.Expanded then
					yOffset4 += countContextLines(v2.Context, 0) * (MainWindow + TextFramePadding)
				end
			end

			local yOffset5 = yOffset3 + yOffset4

			layoutOrder2 += 1

			if yOffset + yOffset5 >= canvasPos.Y then
				if sum < absSize.Y then
					local textColor = Constants.Color.Text
					local image = ""

					if v2.Type == Enum.MessageType.MessageOutput.Value then
						textColor = Constants.Color.Text
					elseif v2.Type == Enum.MessageType.MessageInfo.Value then
						textColor = Constants.Color.HighlightBlue
						image = Constants.Image.Info
					elseif v2.Type == Enum.MessageType.MessageWarning.Value then
						textColor = Constants.Color.WarningYellow
						image = Constants.Image.Warning
					elseif v2.Type == Enum.MessageType.MessageError.Value then
						textColor = Constants.Color.ErrorRed
						image = Constants.Image.Error
					end

					local children2 = ({})
					if v2.Context then
						children2.Layout = Roact.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, TextFramePadding),
						})

						children2.Header = Roact.createElement(BannerButton, {
							size = UDim2.new(1, 0, 0, MainWindow),
							isExpanded = v2.Expanded,
							isExpandable = true,
							layoutOrder = 0,
							hideLines = true,
							onButtonPress = createOnButtonPress(v2), -- inferred equivalent call
						}, {
							Label = Roact.createElement("TextLabel", {
								Text = "Context: {...}",
								TextSize = MainWindow,
								Font = Log,
								TextColor3 = textColor,
								BackgroundTransparency = 1,
								Size = UDim2.new(1, -20, 1, 0),
								Position = UDim2.fromOffset(20, 0),
								TextXAlignment = Enum.TextXAlignment.Left,
							}),
						})

						if v2.Expanded then
							local v3 = { i = 0 }
							addContextEntries(children2, v2.Context, textColor, 0, v3)
						end
					end

					children[layoutOrder2] = Roact.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, yOffset5),
						BackgroundTransparency = 1,
						LayoutOrder = layoutOrder2,
					}, {
						image = Roact.createElement("ImageLabel", {
							Image = image,
							Size = UDim2.new(0, IconHeight, 0, IconHeight),
							Position = UDim2.new(0, IconHeight / 4, 0, (MainWindow - IconHeight) / 2),
							BackgroundTransparency = 1,
						}),
						msg = Roact.createElement("TextLabel", {
							Text = message,
							TextColor3 = textColor,
							TextSize = MainWindow,
							Font = Log,
							TextXAlignment = Enum.TextXAlignment.Left,

							TextWrapped = wordWrap,
							Size = UDim2.new(1, 0, 0, yOffset3),

							Position = UDim2.new(0, TextFrameHeight, 0, 0),
							BackgroundTransparency = 1,
						}),
						context = v2.Context and Roact.createElement("Frame", {
							Size = UDim2.new(1, -TextFrameHeight, 0, yOffset4),
							Position = UDim2.new(0, TextFrameHeight, 0, yOffset3 + TextFramePadding),
							BackgroundTransparency = 1,
						}, children2),
					})
				end

				if yOffset2 < 0 then
					yOffset2 = yOffset
				else
					sum = sum + yOffset5 + TextFramePadding
				end
			end

			yOffset = yOffset + yOffset5 + TextFramePadding

			if charCount < MaxStringSize then
				v = iterator:next()
			else
				local message2 = string.format(
					" -- Could not display entire %d character message because message exceeds max displayable length of %d",
					charCount,
					MaxStringSize
				)
				v = {
					Message = message2,
					CharCount = #message2,
					Type = v2.Type,
					Dims = TextService:GetTextSize(message2, MainWindow, Log, Vector2.new()),
				}
			end
		end
		children.UIListLayout = Roact.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, TextFramePadding),
		})

		children.WindowingPadding = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, yOffset2),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		})
	end

	return Roact.createElement("ScrollingFrame", {
		Size = size,
		BackgroundTransparency = 1,
		VerticalScrollBarInset = 1,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(0, 0, 0, yOffset),
		CanvasPosition = canvasPos,
		LayoutOrder = layoutOrder,
		[Roact.Ref] = self.ref,
	}, children)
end

return LogOutput