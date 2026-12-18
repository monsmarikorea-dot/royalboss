allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// 릴리스 빌드에서 안드로이드 Lint 태스크를 건너뛴다.
// 일부 플러그인(file_selector_android 등)의 lintVitalAnalyzeRelease 가
// Lint 자체 버그(CommentDetector/JavaDocParser NoSuchMethodError)로 크래시해서
// APK 빌드가 깨지는 것을 막기 위함. Lint 는 리포트만 만들 뿐 APK 산출물에는 영향 없음.
// afterEvaluate 는 위의 evaluationDependsOn 때문에 "이미 평가됨" 오류가 나므로 configureEach 사용.
subprojects {
    tasks.configureEach {
        if (name.startsWith("lint")) {
            enabled = false
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
