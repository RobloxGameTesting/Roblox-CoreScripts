local Rodux = require(script.Parent.Rodux)
local Cryo = require(script.Parent.Parent.Cryo)
local buildActionName = require(script.Parent.buildActionName)

return function(p)
	return function()
		return Rodux.createReducer({}, {
			[buildActionName(p)] = function(p, data)
				local statuses = {}
				if #data.ids == 0 then
					statuses[data.keymapper()] = data.status
				else
					for _, id in ipairs(data.ids) do
						local keymapper = data.keymapper(id)
						statuses[keymapper] = data.status
					end
				end

				return Cryo.Dictionary.join(p, statuses)
			end,
		})
	end
end