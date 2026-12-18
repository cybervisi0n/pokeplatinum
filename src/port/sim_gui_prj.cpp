#include <nitro.h>
#include <simulator/sim.h>
#include <simulator/sim_gui.hpp>
#include <simulator/imgui/imgui.hpp>
#include "sim_gui_prj.hpp"
#include "port/debug_field.h"

namespace SIM::GUI {

static bool sCreateMonOpen = false;
static bool sCreateItemOpen = false;
static bool sConfigPrjOpen = false;
static bool sCheatsOpen = false;
static bool sMapJumpOpen = false;

static void MainMenuTab(const char * title, void (*appFunc)(void)) {
    if(ImGui::BeginTabItem(title)) {
        if(appFunc) {
            appFunc();
        }
        ImGui::EndTabItem();
    }
}

void PrjMain() {
    #ifndef SDK_BUILD_ORBIS
    if(ImGui::BeginTabBar("appTabBar", ImGuiTabBarFlags_FittingPolicyScroll)) {
        MainMenuTab("Settings", ConfigPrjMain);
        MainMenuTab("Cheats", CheatsMain);
        MainMenuTab("PokeGen", CreateMonMain);
        MainMenuTab("ItemGen", CreateItemMain);
        if(DEBUG_GetFieldSystem() != nullptr) {
            MainMenuTab("Map Jump",  MapJumpMain);
        }
        ImGui::EndTabBar();
    }
    #endif
}
}