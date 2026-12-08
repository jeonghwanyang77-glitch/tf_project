# ─────────────────────────────────────────────
# Namespace : 리소스 분리 (클러스터 내부에서 각각 앱별로 분리)
# ─────────────────────────────────────────────
apiVersion: v1
kind: Namespace
metadata:
  name: ${APP_NAMESPACE}

# ─────────────────────────────────────────────
# IngressClassParams : ALB 상세 옵션
# EKS ALB의 기본 옵션 설정
# ─────────────────────────────────────────────
apiVersion: eks.amazonaws.com/v1
kind: IngressClassParams                        # 쿠버네티스가 생성할 리소스 유형
metadata:
  name: alb                                     # 리소스 이름
spec:
  scheme: internet-facing                       # 인터넷에서 접근 가능한 PUBLIC ALB 구성

# ─────────────────────────────────────────────
# IngressClass : 컨트롤러 지정
# Ingress를 AWS ALB와 연결하는 클레스 설정
# ─────────────────────────────────────────────
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata:
  name: alb
  annotations:
    ingressclass.kubernetes.io/is-default-class: "true"
spec:
  controller: eks.amazonaws.com/alb
  parameters:                                    # IngressClass리소스는 IngressClassParams 연결(리소스 참조)
    apiGroup: eks.amazonaws.com
    kind: IngressClassParams
    name: alb                                    # 참조 대상 이름

# ─────────────────────────────────────────────
# Ingress : 외부 요청 전달 규칙, 외부 요청에 대한 라우팅 처리
# 트레픽흐름: 인터넷 <-> ALB <-> Ingress <-> Web Service <-> Web Pod(continer)'s <-> Was Service <-> Was Pod(continer)'s <-> rds
# 외부에서 들어온 요청을 public alb를 통해 Web Service에게 전달
# ─────────────────────────────────────────────
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: public-alb                               # 리소스 최종 이름
  namespace: ${APP_NAMESPACE}                    # 소속되는 이름 공간
spec:
  ingressClassName: alb                          # ingressClassName 지정 => alb => 연결
  rules:                                         # 규칙 => 트래픽의 통과 (HTTP, 80포트, ...)
    - http:                                      # http
        paths:
          - path: /                              # url 경로
            pathType: Prefix                     # 기준 경로를 기준으로 하위 경로까지 매칭
            backend:                             # ingress 뒤로 어디로 전달
              service:                           # 서비스를 지정
                name: web-service                # 서비스 이름 : web-service
                port:                            # 포트 지정
                  number: 80                     # 80포트

# 아래처럼 선언 => 상태로 관리 => 쿠버네티스의 컨트롤 플레인은 이 상태를 유지할려고 한다 => 오케스트레이션이 됨
# ─────────────────────────────────────────────
# Web Service : Pod 접근 및 연결
# ─────────────────────────────────────────────
apiVersion: v1
kind: Service                                    # 리소스 종류, pod들의 대변인, 앞단에서 처리
metadata:
  name: web-service                              # 리소스명 정의
  namespace: ${APP_NAMESPACE}                    # 소속 네임스페이스(이름공간) 지정
spec:
  selector:                                      # 라벨 기준으로 다음 대상 리소스 선택
    app: web                                     # 다음 어플리케이션 식별 라벨 web 지정
  ports:                                         # 서비스 포트, 프로토콜 등 목록 지정
    - name: http                                 # 포트의 논리적인 이름 부여
      port: 80                                   # 포트
      targetPort: http                           # 대상 pod의 컨테이너의 처리 프로토콜 포트 -> http
  type: ClusterIP                                # 사전에 정의된 명칭 : 클러스터 내부 전용 Service 유형
                                                 # [v]ClusterIP      : 클러스터 내부 전용(내부 통신용)
                                                 # NodePort          : 클러스터 외부 접근 가능
                                                 # LoadBalancer      : 로드밸런서 역활, 외부/내부 네트워크 공간
                                                 # ExternalName      : 외부 전용
                                                 

# ─────────────────────────────────────────────
# Web Deployment : Web Pod 생성, 복구, 배포,..관리
# ─────────────────────────────────────────────
apiVersion: apps/v1
kind: Deployment                                 # 리소스 유형 (Pod 생성, 복구, 배포,..관리)
metadata:
  name: web                                      # 리소스명 web, pod 관리
  namespace: ${APP_NAMESPACE}                    # 리소스가 속할 네임스페이스
spec:
  replicas: 2                                    # Deployment가 초기 구성할 목표 pod 개수
  selector:                                      # 대상들중에 서칭
    matchLabels:                                 # 라벨이 일치해야한다
      app: web                                   # 라벨명은 web
  template:                                      # Deployment가 실행할 pod의 설계도
    metadata:                                    # pod 메타데이터
      labels:                                    # 라벨
        app: web                                 # 어플리케이션 라벨 web -> 용도 식별용
        tier: frontend                           # 티어 라벨 frontend   -> 계층 식별용
    spec:                                        # pod 스펙 (컨테이너, 스케줄링) 설정
                                                 # 가용 영역(AZ)간에 pod 개수 차이가 절대 1개보다 더 벌어지면 안된다
                                                 # 조건이 맞지 ㅇ낳으면 신규 pod 만들지도 말아라.
                                                 # A동, C동이 pod개수에 대한 편차 간격 조절
      topologySpreadConstraints:                    # pod 가용 영역에서 분산에 대한 스케줄링 조건
        - maxSkew: 1                                # 분산 계산을 할 때 편차의 최대 수 -> 1개이상 벌어지면 안된다
          minDomains: 2                             # 분산 계산을 할 때 최소 적격(가용 가능한) pod의 수(도메인 수)
                                                    # 최소 2개이상 AZ가 살아있고, 스케줄이 가능한 상태일 때 계산 시작
          topologyKey: topology.kubernetes.io/zone  # 노드를 AZ를 분산기준으로 사용
          whenUnsatisfiable: DoNotSchedule          # 분산 조건을 만족 못하면 신규 pod로 배치 보류
          labelSelector:                            # 대상 pod를 찾기 위해 라벨을 이용하여 특정
            matchLabels:
              app: web                              # web은 pod만 대상
      containers:                                # 컨테이너 구성
        - name: web                              # Pod 내부에 생성되는 컨테이너의 이름
          image: ${WEB_IMAGE}                    # 컨테이너를 생성 => 이미지가 필요 => 주소 (bat에서 완성)
          imagePullPolicy: Always                # 컨테이너가 시작하면 레지스트리에서(ecr)에서 이미지 참조를 확인
          ports:                                 # 컨테이너 내부 nginx 구동 => 특정 프로토콜 + 포트 오픈
            - name: http                         # 프로토콜
              containerPort: 80                  # 포트
          resources:                             # 컨테이너 어느 정도 cpu, 메모리를 필요로 하는가 설정
            requests:                            # 요구
              cpu: 50m                           # CPU 0.05, vCPU (t3.micro -> 1vCPU(1000m)의 5%)
              memory: 64Mi                       # 메모리 64Mi => 대략 67.11MB
            limits:                              # 최대 상한선 -> 컨테이너가 사용가능한 최대치
              cpu: 300m                          # CPU 0.3 vCPU
              memory: 256Mi                      # 메모리 256Mi
          readinessProbe:                        # 요청을 받을 준비가 되었는가 검사
            httpGet:
              path: /health                      # 사전에 규정한 url
              port: http
            initialDelaySeconds: 3               # 컨테이너 시작 후 첫 검사할 때까지 대기 시간(초)
            periodSeconds: 10                    # 검사 간격(10초)
            timeoutSeconds: 3                    # 응답 제한 시간 3초
            failureThreshold: 3                  # 실패 시 재시작 시간 3초 후
          livenessProbe:                         # 컨테이너가 정상 동작하는지 검사하여 실패 시 재시작 처리
            httpGet:
              path: /health                      # 사전에 규정한 url
              port: http
            initialDelaySeconds: 10              # 컨테이너 시작 후 첫 검사할 때까지 대기 시간(초)
            periodSeconds: 20                    # 검사 간격(20초)
            timeoutSeconds: 3                    # 응답 제한 시간 3초
            failureThreshold: 3                  # 실패 시 재시작 시간 3초 후

# ─────────────────────────────────────────────
# Web PodDisruptionBudget : 자발적 중단 시 가용성 보호
# ─────────────────────────────────────────────
apiVersion: policy/v1
kind: PodDisruptionBudget                        # 리소스 종류
metadata:
  name: web-pdb                                  # 이름 지정
  namespace: ${APP_NAMESPACE}                    # 네임스페이스 지정 => 소속
spec:
  minAvailable: 1                                # 문제/이유 => pod중단 시 최소 유지해야하는 개수
  selector:
    matchLabels:
      app: web                                   # 대상 pod의 라벨은 오직 web

# ─────────────────────────────────────────────
# Web HorizontalPodAutoscaler : 부하에 따른 Pod 수 조절
# ─────────────────────────────────────────────
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler                    # 부하에 따른 조절에 대한 리소스 (HPA), Autoscaler
metadata:
  name: web-hpa                                  # 이름
  namespace: ${APP_NAMESPACE}
spec:
  scaleTargetRef:                                # 대상 리소스 지정
    apiVersion: apps/v1
    kind: Deployment                             # Deployment 대상
    name: web                                    # 이름 : web
  minReplicas: 2                                 # 최소유지 pod 개수
  maxReplicas: 6                                 # 최대확장 pod 개수
  behavior:                                      # 동작 정책
    scaleDown:                                   # 축소(감소)
      stabilizationWindowSeconds: 300            # 축소 시 복제본 수를 고려하는 시간(초) 설정
  metrics:                                       # 확대/축소 판단 근거 => 평가
    - type: Resource                             # 리소스 사용량
      resource:
        name: cpu                                # cpu 대상
        target:
          type: Utilization                      # 요청 자원량 대비 사용률 기준으로 계산
          averageUtilization: 60                 # CPU 요청 대비 전체 대상 pod의 평균 목표 사용률(%)

# ─────────────────────────────────────────────
# Was Service : Pod 접근 및 연결
# ─────────────────────────────────────────────
apiVersion: v1
kind: Service
metadata:
  name: was-service
  namespace: ${APP_NAMESPACE}
spec:
  selector:
    app: was
  ports:
    - name: http
      port: 8000
      targetPort: http
  type: ClusterIP

# ─────────────────────────────────────────────
# Was Deployment : Was Pod 생성, 복구, 배포,..관리
# ─────────────────────────────────────────────
apiVersion: apps/v1
kind: Deployment
metadata:
  name: was
  namespace: ${APP_NAMESPACE}
spec:
  replicas: 2
  selector:
    matchLabels:
      app: was
  template:
    metadata:
      labels:
        app: was
        tier: backend
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          minDomains: 2
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: was

      containers:
        - name: was
          image: ${WAS_IMAGE}
          imagePullPolicy: Always
          ports:
            - name: http
              containerPort: 8000
          envFrom:
            - secretRef:
                name: rds-secret
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              cpu: 500m
              memory: 512Mi
          readinessProbe:
            httpGet:
              path: /health
              port: http
            initialDelaySeconds: 5
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /health
              port: http
            initialDelaySeconds: 15
            periodSeconds: 20
            timeoutSeconds: 3

# ─────────────────────────────────────────────
# Was PodDisruptionBudget : 자발적 중단 시 가용성 보호
# ─────────────────────────────────────────────
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: was-pdb
  namespace: ${APP_NAMESPACE}
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: was

# ─────────────────────────────────────────────
# Was HorizontalPodAutoscaler : 부하에 따른 Pod 수 조절
# ─────────────────────────────────────────────
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: was-hpa
  namespace: ${APP_NAMESPACE}
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: was
  minReplicas: 2
  maxReplicas: 6
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 300
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60