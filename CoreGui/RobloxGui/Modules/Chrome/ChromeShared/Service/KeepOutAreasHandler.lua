local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local React = require(CorePackages.Packages.React)
local RoactUtils = require(CorePackages.Workspace.Packages.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function fn(vector: Vector2, vector_2: Vector2, list)
	local result = {}
	local x = vector.X
	local y = vector.Y
	local x2 = vector_2.X
	local y2 = vector_2.Y

	local y3 = y2 - y

	local x3 = x
	local x4 = 0

	for _, item in ipairs(list) do
		local x5 = x3 + x4
		table.insert(result, {
			Position = {
				X = x5,
				Y = y,
			},
			Size = {
				X = item.position.X - x5,

				Y = y3,
			},
		})

		x3 = item.position.X
		x4 = item.size.X
	end

	local x5 = x3 + x4
	table.insert(result, {
		Position = {
			X = x5,
			Y = y,
		},
		Size = {
			X = x2 - x5,

			Y = y3,
		},
	})

	return result
end

local function fn2(vector2: Vector2, items)
	local list = {}
	for _, item in pairs(items) do
		table.insert(list, {
			id = item.id,
			size = item.size,
			position = item.position,
		})
	end

	table.sort(list, function(a, b)
		return a.position.X < b.position.X and a.position.X + a.size.X < b.size.X + b.position.X
	end)

	local guiInset = GuiService:GetGuiInset()

	local vector2_2 = Vector2.new(0, 0)
	local vector2_3 = Vector2.new(vector2.X, guiInset.Y)

	local result = fn(vector2_2, vector2_3, list)

	local rect
	for _, item in ipairs(result) do
		if not rect or item.Size.X > rect.Width then
			rect = Rect.new(
				item.Position.X,
				item.Position.Y,
				item.Position.X + item.Size.X,
				item.Position.Y + item.Size.Y
			)
		end
	end

	return rect
end

local function fn3(vector2: Vector2, items) -- 1 equivalent call inferred from this helper
	local topbarInset = fn2(vector2, items)
	if topbarInset then
		GuiService:SetTopbarInset(topbarInset)
	end
end

function KeepOutAreasHandler(_)
	local result = useSelector(function(p)
		return p.displayOptions.screenSize
	end)

	local items = useSelector(function(p)
		return p.displayOptions.keepOutAreas
	end)

	React.useEffect(function()
		fn3(result, items) -- inferred equivalent call
	end, { result, items })
end

return KeepOutAreasHandler