local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local UIBlox = require(CorePackages.Packages.UIBlox)

return function(p, props, size)
	local screenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))

	local myElement
	if not size then
		myElement = Roact.createElement(p, props)
	else
		myElement = Roact.createElement("Frame", { Size = size }, {
			testElement = Roact.createElement(p, props),
		})
	end

	local fragment = Roact.createFragment({
		styleProvider = Roact.createElement(UIBlox.App.Style.AppStyleProvider, {
			style = {
				themeName = "Dark",
				fontName = "Gotham",
			},
		}, { myElement = myElement }),
	})
	local tree = Roact.mount(fragment, screenGui)

	local function fn()
		Roact.unmount(tree)
		screenGui:Destroy()
	end
	return screenGui, fn
end