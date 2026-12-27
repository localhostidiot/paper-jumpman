
#include "handheld_settings_nav.h"
#include <imgui.h>
#include <imgui_internal.h>
#include <cassert>
#include <cstdio>
int main(){
  ImGui::CreateContext();
  auto& io=ImGui::GetIO();
  io.DisplaySize=ImVec2(640,480); io.DeltaTime=1.0f/30;
  io.ConfigFlags|=ImGuiConfigFlags_NavEnableGamepad|ImGuiConfigFlags_NavEnableKeyboard;
  io.BackendFlags|=ImGuiBackendFlags_HasGamepad;
  unsigned char* pixels; int w,h;
  io.Fonts->GetTexDataAsRGBA32(&pixels,&w,&h);
  HandheldSettingsNav nav;
  const std::vector<std::string> cats={"Display","Graphics","Controls","Audio"};
  ImGuiID back=0,control=0;
  auto frame=[&]{
    ImGui::NewFrame();
    ImGui::SetNextWindowPos({0,0}); ImGui::SetNextWindowSize({640,480});
    ImGui::Begin("Settings");
    nav.draw(cats,[](const char* s){return s;},[&](const std::string& tab){
      assert(tab=="Controls");
      ImGui::Button("First controller mapping");
      control=ImGui::GetItemID();
    });
    ImGui::End(); ImGui::Render();
  };
  auto frames=[&](int n){while(n--)frame();};
  auto press=[&](ImGuiKey k){io.AddKeyEvent(k,true);frames(2);io.AddKeyEvent(k,false);frames(2);};
  frames(5);
  assert(nav.selected=="Controls" && !nav.page);
  press(ImGuiKey_GamepadFaceDown);
  assert(nav.page && nav.selected=="Controls");
  press(ImGuiKey_GamepadDpadDown);
  frames(3);
  assert(control && GImGui->NavId==control);
  assert(nav.back());
  frames(4);
  assert(!nav.page && nav.selected=="Controls");
  press(ImGuiKey_GamepadDpadRight);
  assert(nav.page);
  assert(nav.back()); frames(4);
  assert(!nav.back());
  ImGui::DestroyContext();
  puts("Controller A/right enters Controls, D-pad reaches binding, B returns to categories");
}
