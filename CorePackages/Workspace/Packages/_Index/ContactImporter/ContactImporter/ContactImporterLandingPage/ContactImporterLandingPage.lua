local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent
local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation

local useBeginContactImporter = require(ContactImporter.Hooks.useBeginContactImporter)

local function ContactImporterLandingPage()
	local navigation = useNavigation()
	local param = navigation.getParam("extraProps") or {}
	local entryPoint = param.entryPoint

	local _, fn = useBeginContactImporter({ entryPoint = entryPoint })

	local callback = React.useCallback(function()
		if fn then
			fn()
		end
	end, { fn })

	React.useEffect(function()
		callback()
	end, {})
end

return ContactImporterLandingPage