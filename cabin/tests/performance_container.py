"""Test deployment into an external Tomcat installation with a temporary, loopback-only CATALINA_BASE."""
import os
from pathlib import Path
import shutil
import tempfile
from zipfile import ZipFile


def tomcat_command(java, target, port, stack, environment):
    home = Path(os.environ["CATALINA_HOME"]).resolve()
    war = target / "performance.war"
    if not (home / "bin/bootstrap.jar").is_file():
        raise FileNotFoundError("Set CATALINA_HOME to the external Tomcat 11 installation")
    with ZipFile(war) as archive:
        names = archive.namelist()
        assert not any("spring-boot" in item or "tomcat-embed" in item or "BOOT-INF/" in item for item in names)
        assert any("spring-cloud-loadbalancer-" in item for item in names)
        assert "performance/index.html" in names
    base = Path(stack.enter_context(tempfile.TemporaryDirectory(prefix="perf-site-", dir=target)))
    for part in ("conf", "webapps", "work", "temp", "logs"):
        (base / part).mkdir()
    for name in ("catalina.properties", "web.xml", "context.xml"):
        shutil.copyfile(home / "conf" / name, base / "conf" / name)
    (base / "conf/server.xml").write_text(f"""<Server port="-1">
      <Service name="Catalina">
        <Connector address="127.0.0.1" port="{port}" protocol="HTTP/1.1" connectionTimeout="10000" />
        <Engine name="Catalina" defaultHost="localhost">
          <Host name="localhost" appBase="webapps" unpackWARs="true" autoDeploy="false"/>
        </Engine>
      </Service>
    </Server>""", encoding="utf-8")
    shutil.copyfile(war, base / "webapps/ROOT.war")
    environment.update(CATALINA_BASE=str(base), CATALINA_HOME=str(home))
    classpath = os.pathsep.join(str(home / "bin" / jar) for jar in ("bootstrap.jar", "tomcat-juli.jar"))
    return [java, "-Dcatalina.home=" + str(home), "-Dcatalina.base=" + str(base),
            "-Djava.io.tmpdir=" + str(base / "temp"), "-Dfile.encoding=UTF-8",
            "-classpath", classpath, "org.apache.catalina.startup.Bootstrap", "start"]
