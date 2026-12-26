local parent = script.Parent.Parent
local Roact = require(parent.Roact)

local function createRefCache()
	local self = {}

	setmetatable(self, {
		__index = function(_, key)
			local ref = Roact.createRef()
			self[key] = ref

			return ref
		end,
		__tostring = function(self)
			local v = "{"
			for k, item in pairs(self) do
				v = ("%s\n\t%s -> %s"):format(v, tostring(k), tostring(item))
			end
			return v .. "\n}"
		end,
	})

	return self
end

return createRefCache