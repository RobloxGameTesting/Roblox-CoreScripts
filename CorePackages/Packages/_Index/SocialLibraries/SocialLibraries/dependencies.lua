local Package = script.Parent.Parent
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local UIBlox = require(Package.UIBlox)
local RoduxPresence = require(Package.RoduxPresence)
local RoduxFriends = require(Package.RoduxFriends)

return {
	Roact = require(Package.Roact),
	React = require(Package.React),

	UIBlox = UIBlox,
	Foundation = require(Package.Foundation),
	RoactFitComponents = require(Package.RoactFitComponents),
	GenericPagination = require(Package.GenericPagination),
	Cryo = require(Package.Cryo),
	RoactNavigation = require(Package.RoactNavigation),
	Rodux = require(Package.Rodux),
	Lumberyak = require(Package.Lumberyak),
	tutils = require(Package.tutils),
	t = require(Package.t),
	Promise = require(Package.Promise),
	Symbol = require(Package.Symbol),
	LuauPolyfill = require(Package.LuauPolyfill),
	Otter = require(Package.Otter),
	llama = require(Package.llama),
	RoduxPresence = RoduxPresence.config({ keyPath = "SocialLibraries.Presence" }),
	RoduxFriends = RoduxFriends.config({ keyPath = "SocialLibraries.Friends" }),
	enumerate = require(Package.enumerate),
	Players = Players,
	UserInputService = UserInputService,
	Text = require(script.Parent.temp.Text),
	UserModel = require(script.Parent.temp.User),
}