function checkAge(age) {
  return new Promise((resolve, reject) => {
    if (age < 0) {
      const ret = reject(new Error("年龄不能为负"));
      console.log("reject 返回值:", ret); // undefined
      return; // 必须手动 return，否则下面仍会执行
    }

    const ret = resolve({ age, ok: true });
    console.log("resolve 返回值:", ret); // undefined
  });
} 

const a = checkAge(36);

// 方式 1：.then()
a.then((res) => {
  console.log(1,res); // { age: 36, ok: true }
});

checkAge(36)
  .then((res) => {
    throw new Error("处理结果时炸了\n"); // 这里的错，同级 onRejected 接不住
  })
  .catch((err) => {
    console.log("这里能接住:\n", err.message);
  });

// 方式 2：async / await
const res = await checkAge(36);
console.log(2,res); // { age: 36, ok: true }