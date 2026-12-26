local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Roact = require(parent4.Roact)
local React = require(parent4.React)
local BuilderIcons = require(parent4.BuilderIcons)
local migrationSizeExceptions = require(parent.migrationSizeExceptions)

local dict = {
	ImageLabel = "TextLabel",
	ImageButton = "TextButton",
}

local colors = {
	["icons/common/goldrobux"] = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.97, 0.93, 0.72)),
		ColorSequenceKeypoint.new(0.6, Color3.new(0.67, 0.58, 0.36)),
		ColorSequenceKeypoint.new(1, Color3.new(0.99, 0.88, 0.64)),
	}),
	["icons/common/goldrobux_small"] = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.78, 0.71, 0.43)),
		ColorSequenceKeypoint.new(0.5, Color3.new(0.65, 0.55, 0.32)),
		ColorSequenceKeypoint.new(1, Color3.new(0.83, 0.71, 0.44)),
	}),
}

local function fn(vector: UDim2): boolean -- 2 equivalent calls inferred from this helper
	if not vector then
		return true
	end
	return vector.X.Offset ~= 0 and vector.Y.Scale ~= 0 or vector.Y.Offset ~= 0 and vector.X.Scale ~= 0
end

local function fn2(size: UDim2)
	if not fn(size) and (size.X.Offset ~= size.Y.Offset or size.X.Scale ~= size.Y.Scale) and size.X.Offset ~= 0 then -- inferred equivalent call
		local minOffset = math.min(size.X.Offset, size.Y.Offset)
		size = UDim2.fromOffset(minOffset, minOffset)
		return size
	end

	return size
end

local function fn3(vector: UDim2) -- 2 equivalent calls inferred from this helper
	local result = fn(vector) -- inferred equivalent call
	if not result and vector.X.Offset == 0 then
		result = true
	end

	return result
end

local function fn4(udim: UDim2, flag: boolean, p, p2, p3: number) -- 2 equivalent calls inferred from this helper
	local offset = udim.Y.Offset
	if offset ~= 0 and not flag and not migrationSizeExceptions[p2.name] then
		local size_100 = p.Size.Size_100
		local size_600 = p.Size.Size_600
		local v = p3 * 38

		if offset >= size_600 and offset <= v then
			offset = size_600
		else
			offset = math.round(offset / size_100) * size_100
		end
	end
	return offset
end

local function getBuilderIconElement(data, key: string, p, key2: string, p2, p3: number, value: number?)
	assert(
		data.ImageRectOffset == nil and data.ImageRectSize == nil,
		"ImageRect props not supported for migration icons"
	)

	assert(data.SliceCenter == nil and data.SliceScale == nil, "Image slices not supported for migration icons")

	local clone = table.clone(data)
	if typeof(clone.Size) == "table" then
		local size = clone.Size
		clone.Size = size:map(fn2)
		clone.TextScaled = size:map(fn3)
		clone.TextSize = size:map(function(vector)
			return fn4(vector, fn3(vector), p2, p, value or 1) -- inferred equivalent call
		end)
	else
		local size = clone.Size
		clone.Size = fn2(size)
		local textScaled = fn3(size) -- inferred equivalent call
		clone.TextScaled = textScaled
		clone.TextSize = fn4(size, textScaled, p2, p, value or 1) -- inferred equivalent call
	end

	clone.Text = p.name
	clone.FontFace = BuilderIcons.Font[p.variant]

	clone.TextColor3 = clone.ImageColor3 or p2.Color.Content.Emphasis.Color3
	clone.TextTransparency = clone.ImageTransparency or p2.Color.Content.Emphasis.Transparency

	clone.ImageColor3 = nil
	clone.ImageTransparency = nil
	clone.ResampleMode = nil
	clone.ScaleType = nil
	clone.TileSize = nil
	clone.Image = nil

	local entry = dict[key]

	if entry == nil then
		error("Unsupported inner component for image set icon migration: " .. key)
	end

	local children
	if p3 > 0 then
		children = {}

		children.UITextSizeConstraint = Roact.createElement("UITextSizeConstraint", {
			MaxTextSize = clone.TextSize,
		})
	end

	local color = colors[key2]
	if color then
		if children == nil then
			children = {}
		end
		clone.TextColor3 = Color3.new(1, 1, 1)
		children.UIGradient = Roact.createElement("UIGradient", {
			Color = color,
			Rotation = 90,
		})
	end

	if children ~= nil then
		children.Children = Roact.createFragment(data[Roact.Children])
		return Roact.createElement(entry, clone, children)
	end
	return Roact.createElement(entry, clone)
end

return getBuilderIconElement