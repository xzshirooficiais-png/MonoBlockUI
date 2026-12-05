--// ============================================================================
--// MONOBLOCK // OS - THEME MANAGER ADDON (GITHUB EDITION)
--// Handles Monochrome Theme Presets, Custom Theme Registration & Inversion
--// ============================================================================

local ThemeManager = {
	Folder = "MonoBlockOS",
	Library = nil,
}

function ThemeManager:SetLibrary(lib)
	self.Library = lib
end

function ThemeManager:SetFolder(folder)
	self.Folder = folder
end

function ThemeManager:RegisterTheme(name, themeTable)
	if not self.Library then return end
	themeTable.Name = name
	self.Library.Themes[name] = themeTable
end

function ThemeManager:GetThemeList()
	local list = {}
	if not self.Library then return list end
	for k in pairs(self.Library.Themes) do
		table.insert(list, k)
	end
	table.sort(list)
	return list
end

function ThemeManager:ApplyTheme(name, noWipe)
	if not self.Library or not self.Library.Themes[name] then return end
	self.Library:SetTheme(name, noWipe)
	if self.Library.Options["ThemeManager_ThemeList"] then
		self.Library.Options["ThemeManager_ThemeList"]:SetValue(name, true)
	end
end

function ThemeManager:ApplyToGroupbox(groupbox)
	local Library = self.Library
	assert(Library, "[ThemeManager] Call ThemeManager:SetLibrary(Library) first!")

	local themeList = self:GetThemeList()
	local drop = groupbox:AddDropdown("ThemeManager_ThemeList", {
		Text = "MONOCHROME PRESET",
		Values = themeList,
		Default = "Obsidian (Dark)",
		Callback = function(val)
			Library:SetTheme(val)
			Library:Notify("THEME APPLIED", val, 2.0)
		end
	})

	groupbox:AddButton({
		Text = "[ QUICK INVERT DARK/LIGHT ]",
		Sfx = "Toggle",
		Tooltip = "> FLIP BETWEEN OBSIDIAN DARK & PAPER LIGHT",
		Func = function()
			local current = drop.Value
			local nextTheme = (current == "Paper (Light)") and "Obsidian (Dark)" or "Paper (Light)"
			drop:SetValue(nextTheme, false)
		end
	})

	return groupbox
end

function ThemeManager:ApplyToTab(tab)
	assert(self.Library, "[ThemeManager] Call ThemeManager:SetLibrary(Library) first!")
	local grp = tab:AddLeftGroupbox("Themes // Monochrome", "Theme", "[THEME]")
	return self:ApplyToGroupbox(grp)
end

return ThemeManager
