#include <thread>
#include <sys/socket.h>
#include <unistd.h>
#include "payload.hpp"

std::thread payload_start_pipewire_thread();

void capture_cycle() {
  // A socket pair keeps the remote idle: no desktop or portal is required.
  int sockets[2];
  if (socketpair(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0, sockets) != 0) std::exit(1);
  auto& state = InterfaceSingleton::getSingleton();
  state.interface_handle = new Interface(1, 1, 1, 1, SpaVideoFormat_e::RGBA);
  auto* capture = new PipewireScreenCast(sockets[0], 0);
  state.pipewire_handle = capture;
  capture->init("0");
  auto worker = payload_start_pipewire_thread();
  // Wait until the actual worker owns the loop, rather than assuming it ran
  // after a fixed delay. The original hook leaves that ownership behind.
  auto* loop = pw_main_loop_get_loop(capture->pw_mainloop);
  auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(2);
  while (pw_loop_check(loop) == 1) {
    if (std::chrono::steady_clock::now() >= deadline) std::exit(2);
    std::this_thread::sleep_for(std::chrono::milliseconds(1));
  }
  state.interface_handle.load()->pw_stop_flag = true;
  worker.join();
  fprintf(stderr, "Destroying capture after worker exited...\n");
  delete capture;
  state.pipewire_handle = nullptr;
  delete state.interface_handle.load();
  state.interface_handle = nullptr;
  close(sockets[1]);
  fprintf(stderr, "PASS: capture destroyed after worker exited\n");
}

int main() {
  for (int i = 0; i < 3; ++i) capture_cycle();
}
