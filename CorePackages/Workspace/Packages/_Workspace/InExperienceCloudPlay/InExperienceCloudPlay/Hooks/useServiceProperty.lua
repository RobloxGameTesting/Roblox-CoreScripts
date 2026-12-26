local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local parent = InExperienceCloudPlay.Parent

local React = require(parent.React)
local getCloudClientService = require(InExperienceCloudPlay.getCloudClientService)

local function useServiceProperty(instance, propertyName: string)
	local state, setState = React.useState(if instance then instance[propertyName] else nil)

	React.useEffect(function()
		if not instance then
			return nil
		end
		local connection = instance:GetPropertyChangedSignal(propertyName):Connect(function()
			setState(instance[propertyName])
		end)
		return function()
			connection:Disconnect()
		end
	end, { instance, propertyName })

	return state
end

return useServiceProperty