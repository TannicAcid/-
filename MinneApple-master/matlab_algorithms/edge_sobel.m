 function new_image = edge_sobel(~, f, T)
            [m, n] = size(f);
            new_image = zeros(m, n);

            for i = 2:m-1
                for j = 2:n-1
                    new_image(i,j)=abs(f(i-1,j-1)+2*f(i,j-1)+f(i+1,j-1)-f(i-1,j+1)-2*f(i,j+1)-f(i+1,j+1))+abs(f(i+1,j-1)+2*f(i+1,j)+f(i+1,j+1)-f(i-1,j-1)-2*f(i-1,j)-f(i-1,j+1));
                    if new_image(i, j) < T
                        new_image(i, j) = 0;
                    else
                        new_image(i, j) = 255;
                    end
                end
            end
            new_image = uint8(new_image);
        end
