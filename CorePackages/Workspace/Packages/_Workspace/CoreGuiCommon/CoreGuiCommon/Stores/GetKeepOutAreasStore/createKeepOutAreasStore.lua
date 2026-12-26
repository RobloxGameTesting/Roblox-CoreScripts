local parent = script.Parent.Parent.Parent
local GuiService = game:GetService("GuiService")
local parent2 = parent.Parent
local Signals = require(parent2.Signals)
local Cryo = require(parent2.Cryo)
local Display = require(parent2.Display)
local createSignal = Signals.createSignal
local createEffect = Signals.createEffect

return function()
	local signal, fn = createSignal({}, Cryo.Dictionary.equals)

	local function fn2(vector: Vector2, vector_2: Vector2, list)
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

	local function fn3(items)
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
		local viewportSize = Display.GetDisplayStore(false).getViewportSize(false)

		local vector2 = Vector2.new(0, 0)
		local vector2_2 = Vector2.new(viewportSize.X, guiInset.Y)

		local result = fn2(vector2, vector2_2, list)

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

	local function setKeepOutArea(id: string, position: Vector2, size: Vector2)
		local byId = {}
		byId[id] = {
			id = id,
			position = position,
			size = size,
		}

		fn(Cryo.Dictionary.join(signal(false), byId))
	end

	local function removeKeepOutArea(key: string)
		local result = signal(false)
		result[key] = nil
		fn(result)
	end

	local effect = createEffect(function(p)
		local _viewportSize = Display.GetDisplayStore(p).getViewportSize(p)
		local topbarInset = fn3(signal(p))
		if topbarInset then
			GuiService:SetTopbarInset(topbarInset)
		end
	end)

	local function cleanup()
		effect()
	end

	return {
		getKeepOutAreas = signal,
		setKeepOutArea = setKeepOutArea,
		removeKeepOutArea = removeKeepOutArea,
		cleanup = cleanup,
	}
end