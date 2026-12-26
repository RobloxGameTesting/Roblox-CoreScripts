local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local Rodux = require(parent.Rodux)
local configuredRoduxNetworking = require(ProfileQRCode.Networking.configuredRoduxNetworking)
local ShareUrlReducer = require(script.Parent.ShareUrlReducer)

return function()
	return Rodux.combineReducers({
		NetworkStatus = configuredRoduxNetworking.installReducer(),
		ShareUrl = ShareUrlReducer,
	})
end