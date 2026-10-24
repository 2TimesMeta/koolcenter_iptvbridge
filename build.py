#!/usr/bin/env python3
import os, json, hashlib
from string import Template
parent_path = os.path.dirname(os.path.realpath(__file__))
conf_path = os.path.join(parent_path, "config.json.js")
with open(conf_path, "r", encoding="utf-8") as f:
    conf = json.load(f)
module = conf["module"]
module_path = os.path.join(parent_path, module)
open(os.path.join(module_path, "version"), "w").write(conf["version"])
os.system("cd %s && rm -f %s.tar.gz && tar -zcf %s.tar.gz %s" % (parent_path, module, module, module))
with open(os.path.join(parent_path, module + ".tar.gz"), "rb") as f:
    conf["md5"] = hashlib.md5(f.read()).hexdigest()
with open(conf_path, "w", encoding="utf-8") as f:
    json.dump(conf, f, sort_keys=True, indent=4, ensure_ascii=False)
print("build done:", module + ".tar.gz")
