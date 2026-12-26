local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View

local function renderPanel(kind: string, hole, color: Color3, callback, callback2)
	local udim = if kind == "Top" then UDim2.fromScale(1, 1) else UDim2.new()
	return React.createElement(View, {
		Position = if hole ~= nil
			then hole:map(function(rect: Rect?)
				return if rect ~= nil then callback(rect) else UDim2.new()
			end)
			else nil,

		Size = if hole ~= nil
			then hole:map(function(rect: Rect?)
				return if rect ~= nil then callback2(rect) else udim
			end)
			else udim,

		backgroundStyle = { Color3 = color, Transparency = 0 },
		testId = `Library.WorldBackdrop.{kind}`,
	})
end

local function LibraryWorldBackdropView(props)
	local hole = props.hole
	local thickness = props.progress:map(function(value: number)
		return props.cornerRadius * (1 - math.clamp(value, 0, 1))
	end)
	return React.createElement(View, {
		Visible = props.Visible,
		ZIndex = props.ZIndex,
		GroupTransparency = props.transparency,
		tag = "size-full clip",
		testId = "Library.WorldBackdrop",
	}, {
		Top = renderPanel("Top", hole, props.color, function()
			return UDim2.new()
		end, function(value)
			return UDim2.new(1, 0, 0, math.max(0, value.Min.Y))
		end),
		Bottom = renderPanel("Bottom", hole, props.color, function(value)
			return UDim2.fromOffset(0, value.Max.Y)
		end, function(value)
			return UDim2.new(1, 0, 1, math.max(0, -value.Max.Y))
		end),
		Left = renderPanel("Left", hole, props.color, function(value)
			return UDim2.fromOffset(0, value.Min.Y)
		end, function(value)
			return UDim2.fromOffset(math.max(0, value.Min.X), math.max(0, value.Height))
		end),
		Right = renderPanel("Right", hole, props.color, function(value)
			return UDim2.fromOffset(value.Max.X, value.Min.Y)
		end, function(value)
			return UDim2.new(1, math.max(0, -value.Max.X), 0, math.max(0, value.Height))
		end),
		Corners = if hole ~= nil
			then React.createElement(View, {
				Visible = hole:map(function(rect: Rect?)
					return rect ~= nil
				end),
				Position = hole:map(function(rect: Rect?)
					return if rect ~= nil then UDim2.fromOffset(rect.Min.X, rect.Min.Y) else UDim2.new()
				end),
				Size = hole:map(function(rect: Rect?)
					return if rect ~= nil then UDim2.fromOffset(rect.Width, rect.Height) else UDim2.new()
				end),
				backgroundStyle = { Transparency = 1 },
				cornerRadius = thickness:map(function(offset: number)
					return UDim.new(0, offset)
				end),
				stroke = {
					Color = props.color,
					Thickness = thickness,
					Transparency = 0,
					BorderStrokePosition = Enum.BorderStrokePosition.Outer,
				},
				testId = "Library.WorldBackdrop.Corners",
			})
			else nil,
	})
end

return LibraryWorldBackdropView