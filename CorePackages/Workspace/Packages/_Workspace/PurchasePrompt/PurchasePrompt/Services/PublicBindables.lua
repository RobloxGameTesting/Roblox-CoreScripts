local PublicBindables = {}

function PublicBindables.new(p)
	local self = {}

	setmetatable(self, {
		__tostring = function(): string
			return "Service(PublicBindables)"
		end,
	})

	function self.getWindowStateChangedBindable()
		return p.windowStateChangedBindable
	end

	return self
end

return PublicBindables