import express, { Application, Request, Response, NextFunction } from "express";
import promClient from 'prom-client';
import cors from "cors"

const app: Application = express();
const port = 8080;

const greetMessage: string = process.env.MESSAGE || "Hello from DevOps";
const POD_NAME: string = process.env.POD_NAME || "";

app.use(cors())
app.use(express.urlencoded({
    extended: true
}))

app.use(express.json())

const register = new promClient.Registry();
register.setDefaultLabels({
    app: 'greet-app',
});

promClient.collectDefaultMetrics({ register });

const httpRequestTimer = new promClient.Histogram({
    name: 'http_request_duration_ms',
    help: 'Duration of HTTP requests in ms',
    labelNames: ['method', 'route', 'code'],
    buckets: [0.1, 5, 15, 50, 100, 200, 300, 400, 500, 1000],
});

register.registerMetric(httpRequestTimer);

app.get("/metrics", async (req: Request, res: Response, next: NextFunction) => {
    res.setHeader("Content-type", register.contentType);
    res.send(await register.metrics());
    next();
});

app.get("/", (req: Request, res: Response) => {
    const start = Date.now();
    try {
        res.status(200).json(greetMessage);
    } catch (error) {
        console.log(error)
    }
    const responseTimeInMs = Date.now() - start;
    httpRequestTimer.labels(req.method, req.route.path, res.statusCode.toString()).observe(responseTimeInMs);
})

app.get("/health", (req: Request, res: Response) => {
    res.status(200).json({
        "status": "Healthy",
        "pod_name": POD_NAME
    });
})

app.listen(port, () => {
    console.log(`Server is running on port ${port}`);
});