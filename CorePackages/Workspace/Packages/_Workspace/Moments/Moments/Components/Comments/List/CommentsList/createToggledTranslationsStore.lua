local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local function createToggledTranslationsStore()
	local signal, fn = Signals.createSignal({})

	local function toggle(key: string)
		fn(function(p)
			local clone = table.clone(p)
			if clone[key] then
				clone[key] = nil
			else
				clone[key] = true
			end
			return clone
		end)
	end

	return {
		getToggledCommentIds = signal,
		toggle = toggle,
	}
end

return createToggledTranslationsStore