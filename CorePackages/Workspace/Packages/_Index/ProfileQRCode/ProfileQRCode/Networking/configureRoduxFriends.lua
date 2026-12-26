local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local configuredRoduxNetworking = require(script.Parent.configuredRoduxNetworking)

return require(parent.FriendsNetworking).config({ roduxNetworking = configuredRoduxNetworking })