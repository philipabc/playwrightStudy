console.log("1. 同步开始");

setTimeout(() => {
  console.log("4. setTimeout(fn, 0)（宏任务队列）");
}, 0);

Promise.resolve().then(() => {
  console.log("3. Promise.then（微任务队列）");
});

console.log("2. 同步结束");