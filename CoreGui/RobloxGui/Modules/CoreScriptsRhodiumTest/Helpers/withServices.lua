local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local UIBlox = require(CorePackages.Packages.UIBlox)
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local Constants = UIBlox.App.Style.Constants

local Foundation = require(CorePackages.Packages.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local function dumpInstanceTree(child, value)
	value = value or ""
	if child == nil then
		print(value .. "[nil Instance]")
		return
	end

	print(value .. child.Name)
	value ..= "  "
	for _, child2 in ipairs(child:GetChildren()) do
		dumpInstanceTree(child2, value)
	end
end

return function(callback, p, p2, options, props)
	options = options or {}
	props = props or {}

	local store = Rodux.Store.new(p2, options, { Rodux.thunkMiddleware })

	local element = Roact.createElement(RoactRodux.StoreProvider, { store = store }, {
		AppStyleProvider = Roact.createElement(AppStyleProvider, {
			style = {
				themeName = ColorMode.Dark,
				fontName = Constants.FontName.Gotham,
			},
		}, {
			Folder = Roact.createElement("Folder", {}, { Root = Roact.createElement(p, props) }),
		}),
	})
	local text = tostring(p)

	local element2 = Roact.createElement("ScreenGui", {
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		[text] = element,
	})

	local childName = "Test-" .. HttpService:GenerateGUID(false)
	local tree = Roact.mount(element2, CoreGui, childName)

	local text2 = ("game.CoreGui.%s.*[ClassName=Folder].*"):format(childName)

	local success, result = pcall(function()
		callback(text2)
	end)

	if not success then
		print("Test instance tree:\n")
		dumpInstanceTree(CoreGui:FindFirstChild(childName))
		print()
	end

	Roact.unmount(tree)
	if not success then
		error(result)
	end
end