'use strict';
// Sprite sheets are downsampled, rotated and sometimes drawn under a hue filter.
// Make each frame's gutter transparent BEFORE texture filtering. Never trim a
// partial source rectangle: the actor's moving hips and shoulders share a seam.
const cleanSheet=(()=>{
  const cache=new WeakMap();
  return function cleanSheet(image,cols,rows,fx=false){
    if(!image.naturalWidth)return image;
    const cached=cache.get(image);
    if(cached)return cached;
    const w=image.naturalWidth,h=image.naturalHeight;
    const surface=document.createElement('canvas');surface.width=w;surface.height=h;
    const c=surface.getContext('2d');
    c.drawImage(image,0,0);
    let pixels;
    try{pixels=c.getImageData(0,0,w,h);}
    catch(error){
      if(error.name!=='SecurityError')throw error;
      cache.set(image,image);return image; // offline file URLs with opaque origins
    }
    const data=pixels.data;
    const cellW=w/cols,cellH=h/rows;
    const falloff=fx?Math.min(23,Math.min(cellW,cellH)*.10):Math.min(7,Math.min(cellW,cellH)*.038);
    const edge=(index,unit)=>{
      const offset=(index+.5)%unit;
      const t=Math.min(1,Math.max(0,(Math.min(offset,unit-offset)-1.5)/falloff));
      return t*t*(3-2*t);
    };
    const sides=Float32Array.from({length:w},(_,i)=>edge(i,cellW));
    let changed=false;
    for(let y=0;y<h;y++){
      const row=edge(y,cellH);
      for(let x=0,k=y*w*4+3;x<w;x++,k+=4){
        const alpha=data[k];if(!alpha)continue;
        const clean=fx?Math.max(0,(alpha-12)*255/243):Math.max(0,(alpha-4)*255/251);
        data[k]=clean*sides[x]*row;
        if(alpha!==data[k])changed=true;
      }
    }
    if(changed)c.putImageData(pixels,0,0);
    cache.set(image,changed?surface:image);
    return cache.get(image);
  };
})();
