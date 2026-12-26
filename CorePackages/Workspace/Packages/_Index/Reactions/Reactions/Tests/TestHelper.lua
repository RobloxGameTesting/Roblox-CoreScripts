local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local Foundation = require(parent.Foundation)
local FoundationImages = require(parent.FoundationImages)
local React = require(parent.React)

local Constants = require(Reactions.Constants)
local ReactRoblox = require(parent.Dev.ReactRoblox)
local ReactTestingLibrary = require(parent.Dev.ReactTestingLibrary)
local Rhodium = require(parent.Dev.Rhodium)

local FoundationProvider = Foundation.FoundationProvider

local TestHelper = {}

function TestHelper.withFoundation(children, overlayGui, preferences)
	return React.createElement(FoundationProvider, {
		theme = Foundation.Enums.Theme.Dark,
		overlayGui = overlayGui,
		preferences = preferences,
	}, children)
end

function TestHelper.render(subject, container, preferences)
	local result
	ReactRoblox.act(function()
		result = ReactTestingLibrary.render(
			TestHelper.withFoundation({ Subject = subject }, container, preferences),
			if container then { container = container } else nil
		)
	end)
	return result
end

local function TokenProbe(p)
	local tokens = Foundation.Hooks.useTokens()
	p.onTokens(tokens)
	return nil
end

function TestHelper.getTokens()
	local tokens
	TestHelper.runWhileMounted(
		TestHelper.withFoundation({
			Probe = React.createElement(TokenProbe, {
				onTokens = function(tokens2)
					tokens = tokens2
				end,
			}),
		}),
		function() end
	)
	assert(tokens ~= nil, "expected FoundationProvider to provide tokens")
	return tokens
end

function TestHelper.createOverlayGui()
	local testOverlay = Instance.new("ScreenGui")
	testOverlay.Name = "TestOverlay"
	testOverlay.Parent = game:GetService("CoreGui")
	return testOverlay
end

function TestHelper.getExpectedReactionSprite(key: string)
	local reactionIconMapping = Constants.ReactionIconMappings[key]
	local image = FoundationImages.Images[reactionIconMapping]
	return {
		Image = image.Image,
		ImageRectOffset = image.ImageRectOffset,
	}
end

function TestHelper.getReactionSprite(guiObject)
	return {
		Image = guiObject.Image,
		ImageRectOffset = guiObject.ImageRectOffset,
	}
end

function TestHelper.runWhileMounted(p, callback)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Parent = game:GetService("CoreGui")

	local root = ReactRoblox.createRoot(screenGui)

	ReactRoblox.act(function()
		root:render(p)
	end)

	local success, result = pcall(callback, screenGui)

	root:unmount()
	screenGui:Destroy()

	if not success then
		error(result)
	end
end

function TestHelper.findFirstInstance(instance, items)
	for _, descendant in instance:GetDescendants() do
		local flag = true
		for k, item in items do
			local success, result = pcall(function()
				return descendant[k]
			end)
			if not success or result ~= item then
				flag = false
				break
			end
		end
		if flag then
			return descendant
		end
	end
	return nil
end

function TestHelper.countChildren(instance, name: string, callback)
	local firstInstance = TestHelper.findFirstInstance(instance, { Name = name })
	if not firstInstance then
		return 0
	end
	local count = 0
	for _, child in firstInstance:GetChildren() do
		if callback == nil or callback(child) then
			count += 1
		end
	end
	return count
end

function TestHelper.clickInstance(value)
	local element = Rhodium.Element.new(value)
	element:click()
	task.wait()
end

return TestHelper