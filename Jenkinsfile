pipeline {
    agent none

    options {
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        skipDefaultCheckout()
    }

    stages {
        stage('确认 prod 构建') {
            when { branch 'prod' }
            steps {
                timeout(time: 30, unit: 'MINUTES') {
                    input message: '确认已验收 dev 页面，生成 prod 演示包？', ok: '继续构建'
                }
            }
        }

        stage('构建与验证') {
            agent { label 'lab' }
            options { timeout(time: 10, unit: 'MINUTES') }
            stages {
                stage('拉取代码') {
                    steps {
                        checkout scm
                        echo "当前分支：${env.BRANCH_NAME}，构建节点：${env.NODE_NAME}"
                        sh 'git log -1 --oneline'
                    }
                }
                stage('生成页面') {
                    steps {
                        sh 'sh build.sh "$BRANCH_NAME"'
                    }
                }
                stage('检查页面') {
                    steps {
                        sh '''
                            set -eu
                            grep -Fq '<h1>' build/index.html || {
                                echo "测试失败：页面缺少 <h1> 主标题"
                                exit 1
                            }
                            grep -Fq "环境：$BRANCH_NAME" build/index.html
                            echo "页面检查通过"
                        '''
                    }
                }
                stage('归档页面') {
                    steps {
                        archiveArtifacts artifacts: 'build/index.html', fingerprint: true
                    }
                }
            }
        }
    }
}
