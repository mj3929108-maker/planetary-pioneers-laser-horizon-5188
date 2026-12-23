#!/usr/bin/env python3
import os

env = SConscript("godot-cpp/SConstruct")
env.Append(CPPPATH=["src/cpp"])
sources = Glob("src/cpp/*.cpp")

target_name = "bin/libomni_physics.{}.{}.{}{}".format(
    env["platform"],
    env["target"],
    env["arch"],
    env["SHLIBSUFFIX"],
)

library = env.SharedLibrary(target=target_name, source=sources)
Default(library)
