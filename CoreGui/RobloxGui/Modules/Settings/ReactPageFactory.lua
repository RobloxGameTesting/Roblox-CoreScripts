local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)

local ReactPageFactory = {}

local function createNewPage(name: string)
	local newPage = {
		name = name,
		page = nil,
		hubRef = nil,
	}

	function newPage:setPage(page)
		newPage.page = page
	end

	function newPage:createPage(props)
		if not newPage.page then
			return nil
		end

		return React.createElement(newPage.page, props)
	end

	return newPage
end

function ReactPageFactory:createNewPage(name: string)
	return createNewPage(name)
end

return ReactPageFactory